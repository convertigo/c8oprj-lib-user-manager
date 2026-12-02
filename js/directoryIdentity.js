/* Identity of an account signed in through the generic LDAP directory (SignInLDAPBulk). */

// The id of the account is the value of its user id attribute in the directory,
// as SignInADBulk takes its sAMAccountName, whatever the case the person typed.
// Of several values, the one the person typed (ignoring case) wins.
var directoryUserId = function (attribute, typedUser) {
    var typed = String(typedUser == null ? "" : typedUser).replace(/^\s+|\s+$/g, "");
    var first = null;
    if (attribute != null) {
        var values = attribute.getAll();
        while (values.hasMore()) {
            var value = values.next();
            if (value == null) { continue; }
            value = String(value).replace(/^\s+|\s+$/g, "");
            if (value == "") { continue; }
            if (value.toLowerCase() == typed.toLowerCase()) { return value; }
            if (first == null) { first = value; }
        }
    }
    return first != null ? first : typed;
};

// The identities the calling application already has for this login, as a JSON
// array of strings; anything else is no identity.
var parseKnownUsers = function (value) {
    var known = [];
    if (value == null || String(value).replace(/^\s+|\s+$/g, "") == "") { return known; }
    var parsed;
    try {
        parsed = JSON.parse(String(value));
    } catch (e) {
        return known;
    }
    if (!(parsed instanceof Array)) { return known; }
    for (var i = 0; i < parsed.length; i++) {
        if (typeof parsed[i] == "string" && parsed[i].replace(/^\s+|\s+$/g, "") != "") {
            known.push(parsed[i].replace(/^\s+|\s+$/g, ""));
        }
    }
    return known;
};

// The identity of the account: its directory id, lowercased unless the server
// is case-sensitive. An identity the application already has for the same
// account (equal ignoring case) is kept, so that a sign-in never splits one
// person into two users: the exact identity first, else the first known one.
var resolveDirectoryIdentity = function (directoryUser, casesensitive, knownUsers) {
    var identity = String(directoryUser).replace(/^\s+|\s+$/g, "");
    if (String(casesensitive) != "true") {
        identity = identity.toLowerCase();
    }
    var known = knownUsers || [];
    var sameAccount = null;
    for (var i = 0; i < known.length; i++) {
        if (known[i] == identity) { return identity; }
        if (sameAccount == null && known[i].toLowerCase() == identity.toLowerCase()) { sameAccount = known[i]; }
    }
    return sameAccount != null ? sameAccount : identity;
};
