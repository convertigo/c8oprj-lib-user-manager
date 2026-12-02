<#-- This FTL template helps generating the readme.md file of your project -->
<#-- see FTL language documentation : https://freemarker.apache.org/docs/index.html -->

<#-- GLOBALS -->
<#global lineBreak = settings.lineBreak />
<#global locale = "US" />
<#global dictionnary = {
		"installation":	{"US": "Installation"			, "FR": "Installation"},
		"more.info": 	{"US": "For more technical informations"	, "FR": "Pour plus d'informations techniques"},
		"connectors": 	{"US": "Connectors"				, "FR": "Connecteurs"},
		"transactions": {"US": "Transactions"			, "FR": "Transactions"},
		"sequences": 	{"US": "Sequences"				, "FR": "Séquences"},
		"references": 	{"US": "References"				, "FR": "Références"},
		"urlmapper": 	{"US": "Rest Web Service"		, "FR": "Service Web REST"},
		"mappings": 	{"US": "Mappings"				, "FR": "Mappages"},
		"operations": 	{"US": "Operations"				, "FR": "Operations"},
		"parameters": 	{"US": "Parameters"				, "FR": "Paramètres"},
		"mobileapp": 	{"US": "Mobile Application"		, "FR": "Application Mobile"},
		"mobilelib": 	{"US": "Mobile Library"			, "FR": "Librairie Mobile"},
		"pages": 		{"US": "Pages"					, "FR": "Pages"},
		"actions": 		{"US": "Shared Actions"			, "FR": "Actions partagées"},
		"components": 	{"US": "Shared Components"		, "FR": "Composants partagés"},
		"variables": 	{"US": "variables"				, "FR": "variables"},
		"events": 		{"US": "events"					, "FR": "évènements"}
	}
/>
<#-- please modify the global show values as needed -->
<#global show = {
	"toc"			: true,
	"installation"	: true,
	
	"connectors"	: false,
	"transactions"	: true,
	"sequences"		: true,
	
	"references"	: false,
	
	"urlmapper"		: true,
	"mappings"		: true,
	"operations"	: true,
	"parameters"	: true,
	
	"mobileapp"		: true,
	"pages"			: !project.name?starts_with("lib_"),
	"actions"		: true,
	"components"	: true,
	
	"variables"		: true,
	"events"		: true
	} 
/>

<#-- FUNCTIONS -->
<#-- on: returns the show flag for the given key -->
<#function on key>
  <#return show[key]?? && show[key]>
</#function>

<#-- on: test if given dbo has the given key with non empty size -->
<#function has dbo key>
  <#return dbo[key]?? && (dbo[key]?size > 0) >
</#function>

<#-- anchor: generates an anchor link for the given text -->
<#function anchor anchors text>
  <#assign a = ""+ text?lower_case?replace(" ", "-")?replace("/", "")>
  <#if anchors?seq_contains(a)>
  	<#assign f = anchors?filter(s -> s?matches(""+ a + "-(\\d+)"))>
  	<#assign a = ""+ a + "-" + (f?size+1)>
  </#if>
  <#assign anchors += [""+a]>
  <#return a>
</#function>

<#-- on: returns the dictionnary value for the given key -->
<#function help key>
  <#if has(dictionnary, key)>
    <#return dictionnary[key][locale]!key>
  </#if>
  <#return key>
</#function>

<#-- MACROS -->
<#-- header: generates a header with given text as heading and add it to TOC with its anchor link -->
<#macro header toc anchors heading text>
${heading} ${text}${lineBreak}
<#assign a = anchor(anchors, text)>
<#if (heading?keep_before_last("#")?length > 0)>
<#assign toc += "" + heading?keep_before_last("##")?replace("#","    ") + "-" + " ["+text+"](#"+ a +")" + lineBreak>
</#if>
</#macro>

<#-- comment: add given text -->
<#macro comment text>
<#if (text?length > 0) >
${text}${lineBreak}
</#if>
</#macro>

<#-- table: generates a table with given headers and rows -->
<#macro table title headers rows>
<#if (rows?size > 0)>
${title}${lineBreak}
<table>
<tr>
<#list headers as header><th>${header}</th></#list>
</tr>
<#list rows as i>
<tr>
<#list headers as header><td>${i[header]}</td></#list>
</tr>
</#list>
</table>${lineBreak}
</#if>
</#macro>

<#-- installation : add project installation instructions if any -->
<#macro installation>
<#if locale == "US">
1. In your Convertigo Studio use `File->Import->Convertigo->Convertigo Project` and hit the `Next` button
2. In the dialog `Project remote URL` field, paste the text below:
   <table>
     <tr><td>Usage</td><td>Click the copy button</td></tr>
     <tr><td>To contribute</td><td>${lineBreak}
     ```
     ${project.contributeUrl}
     ```
     </td></tr>
     <tr><td>To simply use</td><td>${lineBreak}
     ```
     ${project.usageUrl}
     ```
     </td></tr>
    </table>
3. Click the `Finish` button. This will automatically import the __${project.name}__ project
</#if>
<#if locale == "FR">
1. Dans votre Studio Convertigo, utilisez `File->Import->Convertigo->Convertigo Project` et appuyez sur le bouton `Next`
2. Dans le champ `Project remote URL` de la boîte de dialogue, collez le texte ci-dessous:
   <table>
     <tr><td>Usage</td><td>Cliquez sur le bouton de copie</td></tr>
     <tr><td>Pour contribuer</td><td>${lineBreak}
     ```
     ${lineBreak}${project.contributeUrl}
     ```
     </td></tr>
     <tr><td>Pour simplement utiliser</td><td>${lineBreak}
     ```
     ${lineBreak}${project.usageUrl}
     ```
     </td></tr>
    </table>
3. Cliquez sur le bouton `Finish`. Cela importera automatiquement le projet __${project.name}__
</#if>
${lineBreak}
</#macro>

<#-- authModesSymbols : explains which project symbols are needed for each login mode -->
<#macro authModesSymbols>
## Authentication Modes And Required Symbols

<a id="auth-mode-internal"></a>
### Internal Login (SignIn / CheckSecureToken)

No `lib_UserManager.*` symbol is required for the standard internal login (`SignIn`).

`CheckSecureToken` validates JWT signatures with the Convertigo engine property:

- `CRYPTO_PASSPHRASE` (engine property, not a `lib_UserManager.*` symbol)

The password reset and account confirmation emails (`ForgotPassword`, `ForgotPasswordWithBrand`, `ConfirmAccount`) build their links from a trusted base URL, never from the host of the request:

| symbol                               | Required | Usage |
|--------------------------------------|----------|-------|
| lib_UserManager.publicUrl            | no, see below | Public URL of the server, for example `https://forms.example.com/convertigo`; it may reference an environment variable, for example `%CONVERTIGO_PUBLIC_URL%` |

The base URL of the links is the first of:

1. the symbol `lib_UserManager.publicUrl` (an environment variable it references and that is not defined leaves it unset);
2. the environment variable `CONVERTIGO_PUBLIC_URL`;
3. the engine property *Convertigo Server endpoint URL*;
4. the engine property *Convertigo Server local URL* (`-Dconvertigo.engine.application_server.convertigo.url`, set by C8oCloud), unless it targets the local host;
5. in the Studio only, the URL of the request.

Otherwise the sequences answer with an error (`The public URL of the server is not configured`) and send no email: on a server, the request host (`Host` or `X-Convertigo-Request-Host` header) is never used, whatever the account.

Password reset and account confirmation links are valid for 15 minutes. While the link of an account is still valid no new email is sent, and an account receives at most 3 links per 15 minutes; the answer of the sequence is the same in every case.

Accounts created by the anonymous form publication of earlier C8Oforms versions are refused by `SignIn` and `CheckSecureToken`, according to:

| symbol                                          | Required | Usage |
|-------------------------------------------------|----------|-------|
| lib_UserManager.legacyFormsAnonymousAuthMode    | optional | `enforce` (default: refuse the listed accounts and the detected ones), `inventory` (refuse only the listed accounts), `observe` (log without refusing) or `off` |
| lib_UserManager.legacyFormsAnonymousAccountIds  | optional | Exact IDs of these accounts, separated by commas or whitespace |

<a id="emails-language"></a>
### Email Language And Texts

`AddUser`, `CreateAccount`, `ConfirmAccount`, `ForgotPassword` and `ForgotPasswordWithBrand` take a `lang` input: `en`, `fr`, `es`, `it` or `zh-CN` (any other value falls back to `en`). It sets the language of the email, and `ForgotPassword` and `ForgotPasswordWithBrand` add it to the link. A non-empty `emailBody` or `emailSubject` input is used as is; otherwise the text comes from these optional symbols, the one of the locale first:

| symbol                                          | Usage |
|-------------------------------------------------|-------|
| lib_UserManager.resetPassword.emailBody.`<locale>`, lib_UserManager.resetPassword.emailBody | Body of the password reset email (`ForgotPassword`, `ForgotPasswordWithBrand`) |
| lib_UserManager.resetPassword.emailSubject.`<locale>`, lib_UserManager.resetPassword.emailSubject | Subject of the password reset email |
| lib_UserManager.createAccount.emailBody.`<locale>`, lib_UserManager.createAccount.emailBody | Body of the email sent by `AddUser` |
| lib_UserManager.createAccount.emailSubject.`<locale>`, lib_UserManager.createAccount.emailSubject | Subject of the email sent by `AddUser` |

`ConfirmAccount` uses a built-in subject in the language of the email when `emailSubject` is empty.

<a id="auth-mode-ad"></a>
### Active Directory Login (SignInAD / SignInADBulk)

`SignInAD` and `SignInADBulk` are private: call them from a sequence of your project, which applies its own login policy.

| symbol                               | Required | Usage |
|--------------------------------------|----------|-------|
| lib_UserManager.ldapServer           | yes      | Active Directory LDAP URL (`ldap://host:port` or `ldaps://host:port`) |
| lib_UserManager.ldapBasePath         | yes      | Base DN used to search users |
| lib_UserManager.adminUser            | yes      | Service account used to perform LDAP searches |
| lib_UserManager.adminPassword.secret | yes      | Service account password |
| lib_UserManager.ldapDomainName       | optional | Domain prefix automatically prepended to `user` when needed |

<a id="auth-mode-ldap"></a>
### LDAP Login (SignInLDAPBulk)

| symbol                                          | Required | Usage |
|-------------------------------------------------|----------|-------|
| lib_UserManager.ldapServer                      | yes      | LDAP URL (`ldap://host:port` or `ldaps://host:port`) |
| lib_UserManager.ldapBasePath                    | yes      | Base DN used to search users |
| lib_UserManager.ldapBasePathGroup               | yes      | Base DN used to search groups |
| lib_UserManager.adminUser                       | yes      | LDAP service account |
| lib_UserManager.adminPassword.secret            | yes      | LDAP service account password |
| lib_UserManager.LDAP_USER_ID_ATTRIBUTE          | optional | User identifier attribute (default `uid`) |
| lib_UserManager.LDAP_GROUP_OBJECT_CLASS         | optional | LDAP objectClass used to find groups (default `group`) |
| lib_UserManager.LDAP_GROUP_DISPLAY_ATTRIBUTE    | optional | Group display attribute (default `cn`) |
| lib_UserManager.ldapDomainName                  | optional | Domain prefix helper for user login |
| lib_UserManager.ldapDirectSignInGroups          | optional | Groups (comma or semicolon separated) whose members may call `SignInLDAPBulk` directly from a client, `*` for any directory user; empty (default) refuses direct calls. A sequence of another project calling it keeps its own policy |

The signed-in user is the value of the `LDAP_USER_ID_ATTRIBUTE` attribute of the directory entry, whatever the case typed at sign-in (lowercased when `C8Oforms.LDAP_AD_Casesentsitive` is `false`). A calling sequence may pass, in `knownUsers`, the identities it already has for the login: the one equal to the directory identity ignoring case is kept.

<a id="auth-mode-oauth-openid"></a>
### OpenID/OAuth Login (Google, Microsoft, LinkedIn, OpenID)

OpenID/OAuth login is handled by `lib_OAuth`.

No additional `lib_UserManager.*` symbol is required for provider configuration.
Configure provider credentials and endpoints in the `lib_OAuth` project symbols.
${lineBreak}
</#macro>

<#-- DEFAULT PROJECT TEMPLATE -->

<#-- anchors variable for TOC : do not modify -->
<#assign anchors = [""]>
<#-- toc variable : do not modify -->
<#assign toc = "">

<#-- Please modify below templates as needed -->

<#-- intro variable : add project header and comment -->
<#assign intro>
	<@header toc=toc anchors=anchors heading="#" text=project.label />
	<@comment text=project.comment />
	<@authModesSymbols />
	<#-- you can add your text or own macro call here to add something -->
	<#--
	This is text i want to add after the project comment
	<@my_own_macro my_var='xxxx xxxxx xxxxx'>
	-->
</#assign>

<#-- content variable : add project sub-beans header and comment -->
<#-- you can add your text or own macro call anywhere -->
<#assign content>
<#if on("installation") && (project.url?length > 0) && (project.url != project.name)>
	<@header toc=toc anchors=anchors heading="##" text=help("installation") />
	<@installation />
</#if>
<#if on("references") && has(project,"references")>
  	<@header toc=toc anchors=anchors heading="##" text=help("references") />
  	<#list project.references as reference>
    	<@header toc=toc anchors=anchors heading="###" text=reference.label />
    	<@comment text=reference.comment />
  	</#list>
</#if>
<#if on("sequences") && has(project,"sequences")>
  	<@header toc=toc anchors=anchors heading="##" text=help("sequences") />
  	<#list project.sequences as sequence>
    	<@header toc=toc anchors=anchors heading="###" text=sequence.label />
    	<@comment text=sequence.comment />
    	<#if on("variables") && has(sequence,"variables")>
      		<@table title="**"+help("variables")+"**" headers=["name","comment"] rows=sequence.variables />
    	</#if>
  </#list>
</#if>
<#if on("connectors") && has(project,"connectors")>
  	<@header toc=toc anchors=anchors heading="##" text=help("connectors") />
  	<#list project.connectors as connector>
    	<@header toc=toc anchors=anchors heading="###" text=connector.label />
    	<@comment text=connector.comment />
    	<#if on("transactions") && has(connector,"transactions")>
      		<@header toc=toc anchors=anchors heading="####" text=help("transactions") />
      		<#list connector.transactions as transaction>
        		<@header toc=toc anchors=anchors heading="#####" text=transaction.label />
        		<@comment text=transaction.comment />
        		<#if on("variables") && has(transaction,"variables")>
          			<@table title="**"+help("variables")+"**" headers=["name","comment"] rows=transaction.variables />
        		</#if>
      		</#list>
    	</#if>
  	</#list>
</#if>
<#if on("urlmapper") && has(project,"urlmapper")>
  	<@header toc=toc anchors=anchors heading="##" text=help("urlmapper") />
  	<@comment text=project.urlmapper.comment />
  	<#if on("mappings") && has(project.urlmapper,"mappings")>
	  	<@header toc=toc anchors=anchors heading="###" text=help("mappings") />
	  	<#list project.urlmapper.mappings as mapping>
	    	<@header toc=toc anchors=anchors heading="####" text=mapping.label />
	    	<@comment text=mapping.comment />
	    	<#if on("operations") && has(mapping,"operations")>
	      		<@header toc=toc anchors=anchors heading="#####" text=help("operations") />
	      		<#list mapping.operations as operation>
	        		<@header toc=toc anchors=anchors heading="######" text=operation.label />
	        		<@comment text=operation.comment />
	        		<#if on("parameters") && has(operation,"parameters")>
	          			<@table title="**"+help("parameters")+"**" headers=["name","comment"] rows=operation.parameters />
	        		</#if>
	      		</#list>
	    	</#if>
	  </#list>
	</#if>
</#if>
<#if on("mobileapp") && has(project,"mobileapp")>
	<#assign appname = (project.mobileapp.applicationName?length > 0)
			?string(project.mobileapp.applicationName, (project.name?starts_with("lib_"))?string(help("mobilelib"),help("mobileapp"))) />
  	<@header toc=toc anchors=anchors heading="##" text=appname />
  	<@comment text=project.mobileapp.comment />
  	<#if on("pages") && has(project.mobileapp,"pages")>
	  	<@header toc=toc anchors=anchors heading="###" text=help("pages") />
	  	<#list project.mobileapp.pages as page>
	    	<@header toc=toc anchors=anchors heading="####" text=page.label />
	    	<@comment text=page.comment />
 	  </#list>
	</#if>
  	<#if on("actions") && has(project.mobileapp,"actions")>
	  	<@header toc=toc anchors=anchors heading="###" text=help("actions") />
	  	<#list project.mobileapp.actions as action>
	    	<@header toc=toc anchors=anchors heading="####" text=action.label />
	    	<@comment text=action.comment />
    		<#if on("variables") && has(action,"variables")>
      			<@table title="**"+help("variables")+"**" headers=["name","comment"] rows=action.variables />
    		</#if>
	  </#list>
	</#if>
  	<#if on("components") && has(project.mobileapp,"components")>
	  	<@header toc=toc anchors=anchors heading="###" text=help("components") />
	  	<#list project.mobileapp.components as component>
	    	<@header toc=toc anchors=anchors heading="####" text=component.label />
	    	<@comment text=component.comment />
    		<#if on("variables") && has(component,"variables")>
      			<@table title="**"+help("variables")+"**" headers=["name","comment"] rows=component.variables />
    		</#if>
    		<#if on("events") && has(component,"events")>
      			<@table title="**"+help("events")+"**" headers=["name","comment"] rows=component.events />
    		</#if>
	  </#list>
	</#if>
</#if>
</#assign>


<#-- output project name and comment -->
${intro}
<#-- output project.md link -->
${help("more.info")} : [documentation](./project.md)

<#-- output table of content -->
<#if on("toc")>${toc}</#if>

<#-- output project content -->
${content}
