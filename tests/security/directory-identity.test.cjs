const assert = require('node:assert/strict');
const test = require('node:test');
const vm = require('node:vm');
const { read, bean, expression } = require('./project-source.cjs');

function identity() {
  const context = vm.createContext({});
  vm.runInContext(read('js/directoryIdentity.js'), context);
  return context;
}

// A javax.naming.directory.Attribute with these values.
function attribute(...values) {
  return {
    get: () => values[0],
    getAll: () => {
      let i = 0;
      return { hasMore: () => i < values.length, next: () => values[i++] };
    },
  };
}

test('the identity is the user id of the directory entry, whatever the case typed', () => {
  const { directoryUserId: id } = identity();
  assert.equal(id(attribute('ac1234'), 'AC1234'), 'ac1234');
  assert.equal(id(attribute('AC1234'), ' ac1234 '), 'AC1234');
  // Of several values, the one typed wins, else the first.
  assert.equal(id(attribute('jdoe', 'John.Doe'), 'JOHN.DOE'), 'John.Doe');
  assert.equal(id(attribute('jdoe', 'John.Doe'), 'other'), 'jdoe');
  // An entry without the attribute keeps the login as typed.
  assert.equal(id(null, ' AC1234 '), 'AC1234');
  assert.equal(id(attribute('', ' '), 'AC1234'), 'AC1234');
});

test('an identity the application already has for the account is kept, never a second spelling', () => {
  const { resolveDirectoryIdentity: resolve, parseKnownUsers: known } = identity();
  // Without any known identity: the directory spelling, lowercased unless the server is case-sensitive.
  assert.equal(resolve('ac1234', 'true', []), 'ac1234');
  assert.equal(resolve('AC1234', 'false', []), 'ac1234');
  assert.equal(resolve('AC1234', 'true', []), 'AC1234');
  // The user record created with another case stays the identity.
  assert.equal(resolve('ac1234', 'true', ['AC1234']), 'AC1234');
  assert.equal(resolve('ac1234', 'false', ['Ac1234']), 'Ac1234');
  // The exact spelling wins over the other ones.
  assert.equal(resolve('ac1234', 'true', ['AC1234', 'ac1234']), 'ac1234');
  // Another account is never taken.
  assert.equal(resolve('ac1234', 'true', ['ac12345', 'bc1234']), 'ac1234');
  // Only a JSON array of strings is read.
  assert.deepEqual([...known('["AC1234", " ac1234 ", "", 12, null]')], ['AC1234', 'ac1234']);
  for (const value of [null, '', ' ', 'AC1234', '{"user":"AC1234"}', '[']) {
    assert.deepEqual([...known(value)], [], String(value));
  }
});

// Runs the SignInLDAP step of SignInLDAPBulk against a directory holding the entry uid=ac1234 in group Staff.
function signIn(user, { casesensitive = 'true', knownUsers = '' } = {}) {
  class Hashtable {
    constructor() { this.values = new Map(); }
    put(key, value) { this.values.set(key, value); }
    get(key) { return this.values.get(key); }
  }
  const results = (entries) => {
    let i = 0;
    return { hasMore: () => i < entries.length, next: () => entries[i++] };
  };
  const entry = (dn, attributes) => ({
    getNameInNamespace: () => dn,
    getAttributes: () => ({ get: (name) => (name in attributes ? attribute(...attributes[name]) : null) }),
  });
  const searches = [];
  class InitialLdapContext {
    constructor(env) { this.principal = env.get('SECURITY_PRINCIPAL'); }
    search(base, filter) {
      searches.push(filter);
      if (filter.startsWith('(uid=')) {
        // uid matches ignoring case and the leading and trailing spaces, as LDAP does (RFC 4518)
        const match = filter.slice(5, -1).trim().toLowerCase() === 'ac1234';
        return results(match ? [entry('uid=ac1234,ou=people,dc=example', { uid: ['ac1234'], mail: ['ac1234@example.com'], cn: ['A C'] })] : []);
      }
      return results([entry('cn=Staff,ou=groups,dc=example', { cn: ['Staff'] })]);
    }
    close() {}
  }
  const names = ['INITIAL_CONTEXT_FACTORY', 'PROVIDER_URL', 'SECURITY_AUTHENTICATION', 'SECURITY_PRINCIPAL',
    'SECURITY_CREDENTIALS', 'SECURITY_PROTOCOL', 'REFERRAL'];
  const Context = Object.fromEntries(names.map((name) => [name, name]));
  const context = vm.createContext({
    user, password: 'secret', casesensitive, knownUsers, adminUser: 'service', adminPassword: 'service-password',
    ldapServer: 'ldap://directory:389', ldapBasePath: 'dc=example', domainNameUser: '', userIdAttribute: 'uid',
    groupAttribute: 'groupOfUniqueNames', ldapBasePathGroup: 'ou=groups,dc=example', groupDisplayAttribute: 'cn',
    javax: { naming: { Context, directory: {}, ldap: {}, NamingException: Error } },
    JavaImporter: () => ({ Context, InitialLdapContext, SearchControls: class { setSearchScope() {} }, NamingException: Error }),
    java: { lang: { System: { nanoTime: () => 0 } }, util: { Hashtable } },
    log: { debug() {}, error() {}, warn() {} },
  });
  vm.runInContext(read('js/directorySignInPolicy.js'), context);
  vm.runInContext(read('js/directoryIdentity.js'), context);
  vm.runInContext(expression(bean(read('_c8oProject/sequences/SignInLDAPBulk.yaml'), 'SignInLDAP')), context);
  return {
    error: context.error, loggedIn: context.loggedIn, user: context.canonicalUser,
    memberships: JSON.parse(JSON.stringify(context.groupsToInsert)), searches,
  };
}

test('SignInLDAPBulk signs in the directory account under one identity, whatever the case typed', () => {
  for (const typed of ['ac1234', 'AC1234', ' Ac1234 ']) {
    const signedIn = signIn(typed);
    assert.equal(signedIn.error, false, typed);
    assert.equal(signedIn.loggedIn, true, typed);
    assert.equal(signedIn.user, 'ac1234', typed);
    assert.deepEqual(signedIn.memberships, [{ user: 'ac1234', group: 'ad:Staff' }], typed);
  }
  // The user record the application created with the typed case before stays the identity.
  const kept = signIn('ac1234', { knownUsers: '["AC1234"]' });
  assert.equal(kept.user, 'AC1234');
  assert.deepEqual(kept.memberships, [{ user: 'AC1234', group: 'ad:Staff' }]);
  // An unknown account is not signed in.
  const unknown = signIn('zz9999');
  assert.equal(unknown.loggedIn, false);
});

test('SignInLDAPBulk mirrors the groups and answers with the signed-in identity only', () => {
  const source = read('_c8oProject/sequences/SignInLDAPBulk.yaml');
  const signedInUser = /↓user \[steps\.JsonFieldStep-(\d+)\]/.exec(source)[1];
  assert.match(expression(bean(source, 'Set_authenticated_user')) ?? bean(source, 'Set_authenticated_user'), /canonicalUser/);
  for (const step of ['Call_Sequence1', 'IterateOnExistingGroups']) {
    const block = bean(source, step);
    const userVariable = bean(block, 'user') ?? bean(bean(block, 'Call_Sequence'), 'user');
    assert.ok(userVariable, step);
    assert.match(userVariable, new RegExp(`↑value: ${signedInUser}\\n[\\s\\S]*↑value: \\./text\\(\\)`), step);
    assert.doesNotMatch(userVariable, /\.\/user\/text\(\)/, `${step} must not use the login as typed`);
  }
});

test('a client calling SignInLDAPBulk directly cannot choose a known identity', () => {
  const source = read('_c8oProject/sequences/SignInLDAPBulk.yaml');
  const code = expression(bean(source, 'DirectSignInPolicy'));
  const run = (uri) => {
    const scope = vm.createContext({
      include: (file) => vm.runInContext(read(file), scope),
      context: { httpServletRequest: { getRequestURI: () => uri, getParameter: () => null } },
      com: { twinsoft: { convertigo: { engine: { Engine: { theApp: { databaseObjectsManager: {
        symbolsGetValue: (name) => (name === 'lib_UserManager.ldapDirectSignInGroups' ? '*' : null),
        getCompiledValue: () => '*',
      } } } } } } },
      java: { lang: { SecurityException: class SecurityException extends Error {} } },
      trustedDirectorySetting: () => '',
      knownUsers: '["AC1234"]',
    });
    vm.runInContext(code, scope);
    return scope;
  };
  assert.equal(run('/convertigo/projects/lib_UserManager/.json').knownUsers, '');
  assert.equal(run('/convertigo/projects/C8Oforms/.json').knownUsers, '["AC1234"]');
});
