 <!-- $Header: mxml-VoiceGenie.xsl 120.0.12010000.2 2009/07/28 06:00:20 htank noship $-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" xmlns:driver="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.vgd.Driver" xmlns:cache="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.vgd.Cache" exclude-result-prefixes="p2g driver cache" version="1.0" indent-result="yes">
    

    































    

    <xsl:strip-space elements="rule example item one-of token"/>

    <xsl:variable name="DriverClass" select="'oracle.panama.core.xform.vgd.VoiceGenieDriver'"/>

    <xsl:variable name="driver" select="cache:getDriver($DriverClass)"/>

    <xsl:variable name="timeVariable" select="'PAtime'"/>

    <xsl:variable name="timeExpr">
	<xsl:text>(new Date()).getTime().toString()</xsl:text>
    </xsl:variable>

    <xsl:variable name="space" select="' '"/>

    <xsl:variable name="languageDefined">
	<xsl:choose>
	    <xsl:when test="//SimpleResult/@lang">true</xsl:when>
	    <xsl:otherwise>false</xsl:otherwise>
	</xsl:choose>
    </xsl:variable>

    <xsl:variable name="language" select="//SimpleResult/@lang"/>

    <xsl:variable name="platform" select="//USER-AGENT"/>

    <xsl:template name="GetGlobalProperty">
	<xsl:param name="property"/>

	<xsl:if test="   //SimpleResult[       not(@deviceclass) or       contains(@deviceclass,'voice')   ]/SimpleProperty[       not(@deviceclass) or       contains(@deviceclass,'voice')   ][       @name=$property and       @value   ]      ">
	    <xsl:for-each select="       //SimpleResult[    not(@deviceclass) or    contains(@deviceclass,'voice')       ]/SimpleProperty[    not(@deviceclass) or    contains(@deviceclass,'voice')       ][    @name=$property and    @value       ][    position()=1       ]   ">
		<xsl:value-of select="@value"/>
	    </xsl:for-each>
	</xsl:if>
    </xsl:template>

    <xsl:template name="GeneratedGrammarMIMEType">
        <xsl:param name="mode"/>

	<xsl:value-of select="driver:GeneratedGrammarMIMEType($driver,$mode)"/>
    </xsl:template>

    

    <xsl:template name="DefaultGrammarType"/>

    <xsl:variable name="defaultGrammarType">
        <xsl:call-template name="DefaultGrammarType"/>
    </xsl:variable>

    

    <xsl:variable name="defaultDTMFType"/>

    
    <xsl:variable name="XMLToGrammarVoiceMIMEType">
        <xsl:call-template name="GeneratedGrammarMIMEType">
            <xsl:with-param name="mode" select="'voice'"/>
        </xsl:call-template>
    </xsl:variable>

    <xsl:variable name="XMLToGrammarDTMFMIMEType">
        <xsl:call-template name="GeneratedGrammarMIMEType">
            <xsl:with-param name="mode" select="'dtmf'"/>
        </xsl:call-template>
    </xsl:variable>

    <xsl:variable name="VXMLVersion">
	<xsl:variable name="vxmlv">
	    <xsl:call-template name="GetGlobalProperty">
		<xsl:with-param name="property">voicexml-version</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:choose>
	    <xsl:when test="$vxmlv!=''">
		<xsl:value-of select="$vxmlv"/>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:value-of select="driver:VoiceXMLVersion($driver)"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:variable>

    <xsl:variable name="ANI_Variable" select="'PA_ANI'"/>

    <xsl:template name="ANI_Expression">
        <xsl:choose>
	    <xsl:when test="$VXMLVersion='1.0'">
	        <xsl:text>session.telephone.ani</xsl:text>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:text>session.connection.remote.uri</xsl:text>
	    </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:variable name="ANI_Expr">
        <xsl:call-template name="ANI_Expression"/>
    </xsl:variable>

    <xsl:variable name="DNIS_Variable" select="'PA_DNIS'"/>

    <xsl:template name="DNIS_Expression">
        <xsl:choose>
	    <xsl:when test="$VXMLVersion='1.0'">
	        <xsl:text>session.telephone.dnis</xsl:text>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:text>session.connection.redirect[0].uri</xsl:text>
	    </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:variable name="DNIS_Expr">
        <xsl:call-template name="DNIS_Expression"/>
    </xsl:variable>

    <xsl:template name="NameAttrToExpr">
	<xsl:choose>
	    <xsl:when test="@name=$timeVariable">
		<xsl:value-of select="$timeExpr"/>
	    </xsl:when>

	    <xsl:when test="@name=$ANI_Variable">
		<xsl:value-of select="$ANI_Expr"/>
	    </xsl:when>

	    <xsl:when test="@name=$DNIS_Variable">
		<xsl:value-of select="$DNIS_Expr"/>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:value-of select="@name"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:variable name="empElement" select="driver:SSMLName($driver,'emphasis')"/>
    <xsl:variable name="prosElement" select="driver:SSMLName($driver,'prosody')"/>
    <xsl:variable name="sayasElement" select="driver:SSMLName($driver,'say-as')"/>
    <xsl:variable name="sayasType" select="driver:SSMLName($driver,'say-as-type')"/>


    <xsl:variable name="localOK" select="p2g:getLocalizedMessage('stylesheet.ok')"/>
    <xsl:variable name="localMainMenu" select="p2g:getLocalizedMessage('stylesheet.mainmenu')"/>
    <xsl:variable name="localOr" select="p2g:getLocalizedMessage('stylesheet.or')"/>
    <xsl:variable name="localMaySay" select="p2g:getLocalizedMessage('stylesheet.maysay')"/>
    <xsl:variable name="localAlsoSay" select="p2g:getLocalizedMessage('stylesheet.alsosay')"/>
    <xsl:variable name="localExit" select="p2g:getLocalizedMessage('stylesheet.exit2')"/>
    <xsl:variable name="localGoodbye" select="p2g:getLocalizedMessage('stylesheet.goodbye')"/>
    <xsl:variable name="localNoInput" select="p2g:getLocalizedMessage('stylesheet.noinput')"/>
    <xsl:variable name="localNoMatch" select="p2g:getLocalizedMessage('stylesheet.nomatch')"/>
    <xsl:variable name="localTryLater" select="p2g:getLocalizedMessage('stylesheet.trylater')"/>
    <xsl:variable name="localReturning" select="p2g:getLocalizedMessage('stylesheet.returning')"/>
    <xsl:variable name="localDeadEnd" select="p2g:getLocalizedMessage('stylesheet.deadend')"/>
    <xsl:variable name="localFor" select="p2g:getLocalizedMessage('stylesheet.for')"/>
    <xsl:variable name="localSay" select="p2g:getLocalizedMessage('stylesheet.say')"/>
    <xsl:variable name="localHelp" select="p2g:getLocalizedMessage('stylesheet.help')"/>
    <xsl:variable name="localChoose" select="p2g:getLocalizedMessage('stylesheet.choose')"/>
    <xsl:variable name="localOptions" select="p2g:getLocalizedMessage('stylesheet.options')"/>
    <xsl:variable name="localSkip" select="p2g:getLocalizedMessage('stylesheet.skip')"/>
    <xsl:variable name="localSelectOne" select="p2g:getLocalizedMessage('stylesheet.selectone')"/>
    <xsl:variable name="localTableHeader" select="p2g:getLocalizedMessage('stylesheet.tableheader')"/>
    <xsl:variable name="localTableRows" select="p2g:getLocalizedMessage('stylesheet.tablerows')"/>
    <xsl:variable name="localEmail" select="p2g:getLocalizedMessage('stylesheet.email')"/>
    <xsl:variable name="localPhoneNumber" select="p2g:getLocalizedMessage('stylesheet.phonenumber')"/>

    



























    

    

































    <xsl:variable name="localComplete" select="p2g:getLocalizedMessage('stylesheet.complete')"/>
    <xsl:variable name="localDelete" select="p2g:getLocalizedMessage('stylesheet.delete')"/>
    <xsl:variable name="localDeleting" select="p2g:getLocalizedMessage('stylesheet.deleting')"/>
    <xsl:variable name="localStringsofar" select="p2g:getLocalizedMessage('stylesheet.stringsofar')"/>
    <xsl:variable name="localYourstring" select="p2g:getLocalizedMessage('stylesheet.yourstring')"/>
    <xsl:variable name="localMorehelp" select="p2g:getLocalizedMessage('stylesheet.morehelp')"/>
    <xsl:variable name="localSayalphanum" select="p2g:getLocalizedMessage('stylesheet.sayalphanum')"/>
    <xsl:variable name="localForpunc" select="p2g:getLocalizedMessage('stylesheet.forpunc')"/>
    <xsl:variable name="localSpace" select="p2g:getLocalizedMessage('stylesheet.space')"/>
    <xsl:variable name="localComma" select="p2g:getLocalizedMessage('stylesheet.comma')"/>
    <xsl:variable name="localDash" select="p2g:getLocalizedMessage('stylesheet.dash')"/>
    <xsl:variable name="localSlash" select="p2g:getLocalizedMessage('stylesheet.slash')"/>
    <xsl:variable name="localColon" select="p2g:getLocalizedMessage('stylesheet.colon')"/>
    <xsl:variable name="localDot" select="p2g:getLocalizedMessage('stylesheet.dot')"/>
    <xsl:variable name="localPeriod" select="p2g:getLocalizedMessage('stylesheet.period')"/>
    <xsl:variable name="localHyphen" select="p2g:getLocalizedMessage('stylesheet.hyphen')"/>
    <xsl:variable name="localTohear" select="p2g:getLocalizedMessage('stylesheet.tohear')"/>
    <xsl:variable name="localDeleteprev" select="p2g:getLocalizedMessage('stylesheet.deleteprev')"/>
    <xsl:variable name="localTofinish" select="p2g:getLocalizedMessage('stylesheet.tofinish')"/>
    <xsl:variable name="localSaychar" select="p2g:getLocalizedMessage('stylesheet.saychar')"/>
    <xsl:variable name="localFormorehelp" select="p2g:getLocalizedMessage('stylesheet.formorehelp')"/>
    <xsl:variable name="localZero" select="p2g:getLocalizedMessage('stylesheet.zero')"/>
    <xsl:variable name="localOne" select="p2g:getLocalizedMessage('stylesheet.one')"/>
    <xsl:variable name="localTwo" select="p2g:getLocalizedMessage('stylesheet.two')"/>
    <xsl:variable name="localThree" select="p2g:getLocalizedMessage('stylesheet.three')"/>
    <xsl:variable name="localFour" select="p2g:getLocalizedMessage('stylesheet.four')"/>
    <xsl:variable name="localFive" select="p2g:getLocalizedMessage('stylesheet.five')"/>
    <xsl:variable name="localSix" select="p2g:getLocalizedMessage('stylesheet.six')"/>
    <xsl:variable name="localSeven" select="p2g:getLocalizedMessage('stylesheet.seven')"/>
    <xsl:variable name="localEight" select="p2g:getLocalizedMessage('stylesheet.eight')"/>
    <xsl:variable name="localNine" select="p2g:getLocalizedMessage('stylesheet.nine')"/>

    






    <xsl:variable name="localPageNotFound" select="p2g:getLocalizedMessage('stylesheet.pagenotfound')"/>

    





    <xsl:variable name="localInvalidFormat" select="p2g:getLocalizedMessage('stylesheet.invalidformat')"/>

    





    <xsl:variable name="localSemanticError" select="p2g:getLocalizedMessage('stylesheet.semanticerror')"/>

    <xsl:variable name="localUniversalExit" select="p2g:getLocalizedMessage('stylesheet.universal.exit')"/>

    <xsl:variable name="localUniversalHelp" select="p2g:getLocalizedMessage('stylesheet.universal.help')"/>

    <xsl:variable name="localUniversalCancel" select="p2g:getLocalizedMessage('stylesheet.universal.cancel')"/>


    <xsl:variable name="localUniversalMainMenu" select="p2g:getLocalizedMessage('stylesheet.universal.mainmenu')"/>

    

    <xsl:variable name="voiceProperties" select="      concat(   $space,   'type-subdialog-url',   $space,   'type-subdialog-return',   $space,   'skip-nonmandatory-cmd',   $space,   'voicexml-version',   $space,   'universals',   $space,   'catspeech_matchClass',   $space,   'catspeech_preprocessClass',   $space      )  "/>

    

    <xsl:variable name="acceptedMIMETypes" select="      concat(   $space,   'text/vnd.oracle.mobilexml',   $space,   'text/vxml',   $space,   'text/x-vxml',   $space,   'application/vxml',   $space,   'application/x-vxml',   $space      )  "/>

    <xsl:template name="ProcessLinkActions">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   *[       self::Action or       self::SimpleAction   ][       @type and       not(    @type='continue' or    @type='accept' or    @type='ACCEPT' or    @type='help' or    @type='HELP' or    @type='nospeech' or    @type='NOSPEECH' or    @type='noinput' or    @type='NOINPUT' or    @type='nomatch' or    @type='NOMATCH' or    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR' or    @type='prev' or    @type='PREV' or    @type='badnext' or    @type='BADNEXT' or    @type='cancel' or    @type='CANCEL' or    @type='exit' or    @type='EXIT'       )   ]      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="   *[       self::Action or       self::SimpleAction   ][       @type='continue' or       @type='accept' or       @type='ACCEPT'   ][       @dtmf or       @label or       @voicelabel or       ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or       ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]   ][       name(..)!='SimpleFormItem' and       name(..)!='SimpleFormSelect'   ]      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="ProcessLinkActionsInMenu">
	<xsl:param name="id"/>

	<xsl:apply-templates select="   *[       self::Action or       self::SimpleAction   ][       @type and       not(    @type='continue' or    @type='accept' or    @type='ACCEPT' or    @type='help' or    @type='HELP' or    @type='nospeech' or    @type='NOSPEECH' or    @type='noinput' or    @type='NOINPUT' or    @type='nomatch' or    @type='NOMATCH' or    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR' or    @type='prev' or    @type='PREV' or    @type='badnext' or    @type='BADNEXT' or    @type='cancel' or    @type='CANCEL' or    @type='exit' or    @type='EXIT'       )   ]      " mode="inMenu">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="   *[       self::Action or       self::SimpleAction   ][       @type='continue' or       @type='accept' or       @type='ACCEPT'   ][       @dtmf or       @label or       @voicelabel or       ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or       ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]   ][       not(name(..)='SimpleFormItem') and       not(name(..)='SimpleFormSelect')   ]      " mode="inMenu">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="ProcessCatchs">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   *[       self::Action or       self::SimpleAction   ][       @type='help' or       @type='HELP' or       @type='nospeech' or       @type='NOSPEECH' or       @type='noinput' or       @type='NOINPUT' or       @type='nomatch' or       @type='NOMATCH' or       @type='anyerror' or       @type='ANYERROR' or       @type='error' or       @type='ERROR' or       @type='badnext' or       @type='BADNEXT' or       @type='prev' or       @type='PREV' or       @type='cancel' or       @type='CANCEL' or       @type='exit' or       @type='EXIT'   ]      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="SimpleHelp|SimpleCatch">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="ProcessParentLinksAndCatchs">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   ../*[       self::Action or       self::SimpleAction   ][       @type and       not(    @type='continue' or    @type='accept' or    @type='ACCEPT'       )   ]      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="   ../*[       self::Action or       self::SimpleAction   ][       @type='continue' or       @type='accept' or       @type='ACCEPT'   ][       @dtmf or       @label or       @voicelabel or       ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or       ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]   ][       name(..)!='SimpleFormItem' and       name(..)!='SimpleFormSelect'   ]      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="../SimpleHelp|../SimpleCatch">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="ProcessParentLinksAndCatchsInMenu">
	<xsl:param name="id"/>

	<xsl:apply-templates select="   ../*[       self::Action or       self::SimpleAction   ][       @type and       not(    @type='continue' or    @type='accept' or    @type='ACCEPT'       )   ]      " mode="inMenu">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="   ../*[       self::Action or       self::SimpleAction   ][       @type='continue' or       @type='accept' or       @type='ACCEPT'   ][       @dtmf or       @label or       @voicelabel or       ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or       ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]   ][       name(..)!='SimpleFormItem' and       name(..)!='SimpleFormSelect'   ]      " mode="inMenu">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>

	<xsl:apply-templates select="../SimpleHelp|../SimpleCatch">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="ItemFilled">
	<xsl:param name="filledType"/>
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>
	<xsl:param name="subdialogResult"/>
	<xsl:param name="typeSubdialogReturnParam"/>

	<filled>
	    <assign name="{@name}">
		<xsl:attribute name="expr">
		    <xsl:choose>
			<xsl:when test="$filledType='subdialog'">
			    <xsl:value-of select="$subdialogResult"/>
			    <xsl:text>.</xsl:text>
			    <xsl:value-of select="$typeSubdialogReturnParam"/>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:text>xxxxxLocalVar_</xsl:text>
			    <xsl:value-of select="@name"/>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:attribute>
	    </assign>

	    <xsl:apply-templates select="       *[    (        (     name(.)='Action' or     name(.)='SimpleAction'        ) and        (     @type='continue' or     @type='accept' or     @type='ACCEPT'        )    ) or    (        name(.)='SimpleBind' and        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or     contains(@modality,'audio')        ]/SimpleFinish[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or     contains(@modality,'audio')        ]    )       ]   " mode="lastActions">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>
	</filled>
    </xsl:template>

    <xsl:template name="PreTarget">
	<xsl:choose>
	    <xsl:when test="@number">
		<xsl:text>callto:</xsl:text><xsl:value-of select="@number"/>
	    </xsl:when>

	    <xsl:when test="@intarget">
		<xsl:value-of select="@intarget"/>
	    </xsl:when>

	    <xsl:when test="@static_target">
		<xsl:value-of select="@static_target"/>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:value-of select="@target"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="Target">
	<xsl:param name="formTarget"/>

	<xsl:variable name="pretarget">
	    <xsl:call-template name="PreTarget"/>
	</xsl:variable>

	<xsl:choose>
	    <xsl:when test="       starts-with($pretarget,'callto:') or       starts-with($pretarget,'tel:') or       starts-with($pretarget,'phone://')   ">
		<xsl:text>#</xsl:text><xsl:call-template name="MakeId">
		    <xsl:with-param name="type">CallTo</xsl:with-param>
		</xsl:call-template>
	    </xsl:when>

	    <xsl:when test="$pretarget!=''">
		<xsl:value-of select="$pretarget"/>
	    </xsl:when>

	    <xsl:when test="       (    name(.)='Action' or    name(.)='SimpleAction'       ) and       @type and       not(    @type='help' or    @type='HELP' or    @type='nospeech' or    @type='NOSPEECH' or    @type='noinput' or    @type='NOINPUT' or    @type='nomatch' or    @type='NOMATCH' or    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR' or    @type='cancel' or    @type='CANCEL' or    @type='badnext' or    @type='BADNEXT' or    @type='prev' or    @type='PREV' or    @type='exit' or    @type='EXIT'       ) and       name(..)='SimpleForm'   ">
		<xsl:value-of select="$formTarget"/>
	    </xsl:when>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="AddFetchAudio">
	<xsl:param name="fetchaudio"/>

	<xsl:if test="$fetchaudio!=''">
	    <xsl:attribute name="fetchaudio">
		<xsl:value-of select="$fetchaudio"/>
	    </xsl:attribute>
	</xsl:if>
    </xsl:template>

    <xsl:template name="AddEncType">
        <xsl:choose>
	    <xsl:when test="name(.)='SimpleResult'"/>

	    <xsl:when test="       @enctype and       (           name(.)='SimpleAction' or           name(.)='SimpleForm' or           name(.)='SimpleSubmit'       )   ">
	        <xsl:attribute name="enctype">
		    <xsl:value-of select="@enctype"/>
		</xsl:attribute>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:for-each select="..">
		    <xsl:call-template name="AddEncType"/>
		</xsl:for-each>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="Transition">
	<xsl:param name="formTarget"/>
	<xsl:param name="id"/>
	<xsl:param name="fetchaudio"/>
	<xsl:param name="formLocalInputs"/>

	<xsl:variable name="pretarget">
	    <xsl:call-template name="PreTarget"/>
	</xsl:variable>

	<xsl:variable name="target">
	    <xsl:call-template name="Target">
		<xsl:with-param name="formTarget" select="$formTarget"/>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:if test="$target!=''">
	    <xsl:choose>
		<xsl:when test="starts-with($target,'#')">
		    <xsl:if test="        starts-with($pretarget,'callto:') or        starts-with($pretarget,'tel:') or        starts-with($pretarget,'phone://')    ">
			<assign name="xxxxxCallBack" expr="'{$id}'"/>
		    </xsl:if>

		    <goto next="{$target}">
			<xsl:call-template name="AddCaching"/>

			<xsl:if test="$fetchaudio!=''">
			    <xsl:attribute name="fetchaudio">
				<xsl:value-of select="$fetchaudio"/>
			    </xsl:attribute>
			</xsl:if>
		    </goto>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:variable name="namelist">
			<xsl:choose>
			    <xsl:when test="         SimpleName[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')         ]     ">
				<xsl:for-each select="      SimpleName[          not(@modality or @deviceclass) or          contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]         ">
				    <xsl:value-of select="concat(@name,$space)"/>
				</xsl:for-each>
			    </xsl:when>

			    <xsl:when test="         (      name(.)='Action' or      name(.)='SimpleAction'         ) and         @type and         not(      @type='help' or      @type='HELP' or      @type='nospeech' or      @type='NOSPEECH' or      @type='noinput' or      @type='NOINPUT' or      @type='nomatch' or      @type='NOMATCH' or      @type='anyerror' or      @type='ANYERROR' or      @type='error' or      @type='ERROR' or      @type='cancel' or      @type='CANCEL' or      @type='badnext' or      @type='BADNEXT' or      @type='prev' or      @type='PREV' or      @type='exit' or      @type='EXIT'         ) and         name(..)='SimpleForm'     ">
				<xsl:value-of select="$formLocalInputs"/>
			    </xsl:when>
			</xsl:choose>
		    </xsl:variable>

		    <xsl:choose>
			<xsl:when test="$namelist=''">
			    <goto next="{$target}">
				<xsl:call-template name="AddCaching"/>

				<xsl:if test="$fetchaudio!=''">
				    <xsl:attribute name="fetchaudio">
					<xsl:value-of select="$fetchaudio"/>
				    </xsl:attribute>
				</xsl:if>
			    </goto>
			</xsl:when>

			<xsl:otherwise>
			    <submit next="{$target}">
				<xsl:call-template name="AddCaching"/>

				<xsl:call-template name="AddEncType"/>

				<xsl:if test="$fetchaudio!=''">
				    <xsl:attribute name="fetchaudio">
					<xsl:value-of select="$fetchaudio"/>
				    </xsl:attribute>
				</xsl:if>

				<xsl:if test="@method">
				    <xsl:attribute name="method">
					<xsl:value-of select="@method"/>
				    </xsl:attribute>
				</xsl:if>

				<xsl:attribute name="namelist">
				    <xsl:value-of select="$namelist"/>
				</xsl:attribute>
			    </submit>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:if>
    </xsl:template>

    <xsl:template name="Reprompt">
	<xsl:if test="   @reprompt and   (       (@reprompt='y') or       (@reprompt='Y') or       (@reprompt='true')   )      ">
	    <reprompt/>
	</xsl:if>
    </xsl:template>

    <xsl:template name="CatchContents">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   SimpleGo |   SimpleRefresh |   SimpleClear |   SimpleReprompt |   SimpleExit |   SimpleDisconnect |   SimplePrev |   SimpleSubmit |   SimpleSwitch |   SimpleTextItem |   SimpleTitle |   text() |   dollar |   SimpleHref |   SimpleSpeech |   pros |   sayas |   div |   SimpleEm |   emp |   em |   SimpleStrong |   SimpleSpan |   SimpleUnderline |   Strong |   SimpleBreak |   break |   SimpleValue |   value |   SimpleAudio |   audio |   SimpleImage |   SimplePhone |   SimpleEmail      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="RenderFullOutput">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   SimpleTextItem |   SimpleTitle |   text() |   dollar |   SimpleHref |   SimpleSpeech |   pros |   sayas |   div |   SimpleEm |   emp |   em |   SimpleStrong |   SimpleSpan |   SimpleUnderline |   Strong |   SimpleBreak |   break |   SimpleValue |   value |   SimpleAudio |   audio |   SimpleImage |   SimplePhone |   SimpleEmail      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="RenderOutput">
	<xsl:apply-templates select="   text() |   dollar |   SimpleHref |   SimpleSpeech |   pros |   sayas |   div |   SimpleEm |   emp |   em |   SimpleStrong |   SimpleSpan |   SimpleUnderline |   Strong |   SimpleBreak |   break |   SimpleValue |   value |   SimpleAudio |   audio |   SimpleImage |   SimplePhone |   SimpleEmail      "/>
    </xsl:template>

    <xsl:template name="FlattenText">
	<xsl:apply-templates select="   text() |   dollar |   SimpleHref |   SimpleSpeech |   pros |   sayas |   div |   SimpleEm |   emp |   em |   SimpleStrong |   SimpleSpan |   SimpleUnderline |   Strong |   SimpleAudio |   audio |   SimpleImage      " mode="flatten"/>
    </xsl:template>

    <xsl:template match="text()" mode="flatten">
	<xsl:value-of select="translate(.,' ',$space)"/>
    </xsl:template>

    <xsl:template match="text()">
	<xsl:value-of select="translate(.,' ',$space)"/>
    </xsl:template>

    <xsl:template match="text()" mode="lowerCase">
	<xsl:value-of select="   translate(       translate(.,' ',$space),       'ABCDEFGHIJKLMNOPQRSTUVWXYZ',       'abcdefghijklmnopqrstuvwxyz'   )      "/>
    </xsl:template>

    <xsl:template match="dollar" mode="flatten">
	<xsl:text>$</xsl:text>
    </xsl:template>

    <xsl:template match="      SimpleHref |      SimpleSpeech |      pros |      sayas |      div |      SimpleEm |      emp |      em |      SimpleStrong |      SimpleSpan |      SimpleUnderline |      Strong |      SimpleAudio |      audio |      SimpleImage |      SimplePhone |      SimpleEmail  " mode="flatten">
	<xsl:call-template name="FlattenText"/>
    </xsl:template>

    <xsl:template name="GenerateAutoPrompt">
	<xsl:param name="labelCount"/>
	<xsl:param name="voiceKeyCount"/>
	<xsl:param name="itemCount"/>

	<xsl:for-each select="   SimpleMenuItem[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       not(@mimetype) or       contains($acceptedMIMETypes,concat($space,@mimetype,$space))   ] |   SimpleFormOption[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ] |   SimpleOptGroup[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]/SimpleFormOption[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ] |   SimpleBind[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       SimpleMatch[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/*[    self::SimpleGrammar or    self::SimpleDTMF       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ] and       SimpleMatch[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/*[    self::SimpleMItem       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ][       SimpleDisplay[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/SimpleTextItem[    not(modality) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ]      ">
	    <xsl:choose>
		<xsl:when test="$voiceKeyCount=0">
		    <xsl:choose>
			<xsl:when test="position()=1"/>
			<xsl:when test="position()=last()">
			    <break size="small"/>
			    <xsl:value-of select="$localOr"/>
			    <xsl:value-of select="$space"/>
			</xsl:when>
			<xsl:otherwise><break size="small"/></xsl:otherwise>
		    </xsl:choose>

		    <xsl:choose>
			<xsl:when test="name(.)='SimpleBind'">
			    <xsl:for-each select="         SimpleDisplay[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')         ]/SimpleTextItem[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')         ]     ">
				<xsl:call-template name="RenderOutput"/>
			    </xsl:for-each>
			</xsl:when>

			<xsl:when test="@voiceitem">
			    <xsl:value-of select="@voiceitem"/>
			</xsl:when>

			<xsl:when test="     SimpleTextItem[         not(@modality or @deviceclass) or         contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')     ]        ">
			    <xsl:for-each select="         SimpleTextItem[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')         ]     ">
				<xsl:call-template name="RenderOutput"/>
			    </xsl:for-each>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:apply-templates select="text()"/>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:call-template name="GenerateForSayPrompt"/>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:for-each>

	<xsl:if test="$itemCount!=0">
	    <break size="small"/>
	    
	</xsl:if>

	<xsl:if test="$labelCount!=0">
	    <xsl:value-of select="$space"/>
	    <xsl:choose>
		<xsl:when test="$itemCount!=0">
		    <xsl:value-of select="$localAlsoSay"/>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:value-of select="$localMaySay"/>
		</xsl:otherwise>
	    </xsl:choose>
	    <xsl:value-of select="$space"/>
	    <xsl:call-template name="GenerateActionLabels">
		<xsl:with-param name="okCount" select="0"/>
	    </xsl:call-template>
	    <break size="small"/>
	</xsl:if>
    </xsl:template>

    <xsl:template name="GetCount">
	<xsl:choose>
	    <xsl:when test="@count">
		<xsl:attribute name="count">
		   <xsl:value-of select="@count"/>
		</xsl:attribute>
	    </xsl:when>

	    <xsl:when test="@ordinal">
		<xsl:attribute name="count">
		   <xsl:value-of select="@ordinal"/>
		</xsl:attribute>
	    </xsl:when>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="LabelCount">
	<xsl:value-of select="   count(       *[    self::Action or    self::SimpleAction       ][    @type and    not(        @type='help' or        @type='HELP' or        @type='noinput' or        @type='NOINPUT' or        @type='nospeech' or        @type='NOSPEECH' or        @type='nomatch' or        @type='NOMATCH' or        @type='anyerror' or        @type='ANYERROR' or        @type='error' or        @type='ERROR' or        @type='cancel' or        @type='CANCEL' or        @type='badnext' or        @type='BADNEXT' or        @type='prev' or        @type='PREV' or        @type='exit' or        @type='EXIT'    )       ][    @label or    @voicelabel       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ][    not(@mimetype) or    contains($acceptedMIMETypes,concat($space,@mimetype,$space))       ] |       SimpleBind[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ][    SimpleMatch[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/*[        self::SimpleGrammar or        self::SimpleDTMF    ][        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ] and not (        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/*[     self::SimpleMItem        ][     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    )       ][    SimpleDisplay[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/SimpleTextItem[        not(modality) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ]   )      "/>
    </xsl:template>

    <xsl:template name="GenerateActionLabels">
	<xsl:param name="okCount"/>

	<xsl:variable name="labelCount">
	    <xsl:call-template name="LabelCount"/>
	</xsl:variable>

	<xsl:if test="$okCount!=0">
	    <xsl:choose>
		<xsl:when test="$labelCount=0">
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="translate($localOK,'abcdefghijklmnopqrstuvwxyz','ABCDEFGHIJKLMNOPQRSTUVWXYZ')"/>
		</xsl:when>

		<xsl:when test="$labelCount=1">
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="translate($localOK,'abcdefghijklmnopqrstuvwxyz','ABCDEFGHIJKLMNOPQRSTUVWXYZ')"/>
		    <break size="small"/>
		    
		    <xsl:value-of select="$localOr"/>
		    <xsl:value-of select="$space"/>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="translate($localOK,'abcdefghijklmnopqrstuvwxyz','ABCDEFGHIJKLMNOPQRSTUVWXYZ')"/>
		    <break size="small"/>
		    
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:if>

	<xsl:for-each select="   *[       self::Action or       self::SimpleAction   ][       @type and       not(    @type='help' or    @type='HELP' or    @type='noinput' or    @type='NOINPUT' or    @type='nospeech' or    @type='NOSPEECH' or    @type='nomatch' or    @type='NOMATCH' or    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR' or    @type='cancel' or    @type='CANCEL' or    @type='badnext' or    @type='BADNEXT' or    @type='prev' or    @type='PREV' or    @type='exit' or    @type='EXIT'       )   ][       @label or       @voicelabel   ][       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       not(@mimetype) or       contains($acceptedMIMETypes,concat($space,@mimetype,$space))   ] |   SimpleBind[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       SimpleMatch[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/*[    self::SimpleGrammar or    self::SimpleDTMF       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ] and not (    SimpleMatch[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/*[        self::SimpleMItem    ][        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       )   ][       SimpleDisplay[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/SimpleTextItem[    not(modality) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ]      ">
	    <xsl:choose>
		<xsl:when test="position()=1"/>
		<xsl:when test="position()=last()">
		    <break size="small"/>
		    
		    <xsl:value-of select="$localOr"/>
		    <xsl:value-of select="$space"/>
		</xsl:when>
		<xsl:otherwise><break size="small"/></xsl:otherwise>
	    </xsl:choose>

	    <xsl:choose>
		<xsl:when test="name(.)='SimpleBind'">
		    <xsl:for-each select="        SimpleDisplay[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/SimpleTextItem[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    ">
			<xsl:call-template name="RenderOutput"/>
		    </xsl:for-each>
		</xsl:when>

		<xsl:when test="@voicelabel">
		    <xsl:value-of select="@voicelabel"/>
		</xsl:when>

		<xsl:when test="@label">
		    <xsl:value-of select="@label"/>
		</xsl:when>
	    </xsl:choose>
	</xsl:for-each>
    </xsl:template>

    <xsl:template name="AddCaching">
	<xsl:for-each select="   SimpleCache[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]      ">
	    <xsl:if test="@policy">
		<xsl:choose>
		    <xsl:when test="        (     (@policy='public') or     (@policy='private') or     (@policy='both')        ) and        $VXMLVersion='1.0'    ">
			<xsl:choose>
			    <xsl:when test="name(..)='SimpleResult'">
				<property name="caching" value="fast"/>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:attribute name="caching">
				    <xsl:text>fast</xsl:text>
				</xsl:attribute>
			    </xsl:otherwise>
			</xsl:choose>
		    </xsl:when>

		    <xsl:when test="@policy='none'">
			<xsl:choose>
			    <xsl:when test="name(..)='SimpleResult'">
				<xsl:choose>
				    <xsl:when test="$VXMLVersion='1.0'">
					<property name="caching" value="safe"/>
				    </xsl:when>

				    <xsl:otherwise>
					<property name="audiomaxage" value="0"/>
					<property name="documentmaxage" value="0"/>
					<property name="grammarmaxage" value="0"/>
					<property name="scriptmaxage" value="0"/>
					<property name="objectmaxage" value="0"/>
				    </xsl:otherwise>
				</xsl:choose>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:choose>
				    <xsl:when test="$VXMLVersion='1.0'">
				        <xsl:attribute name="caching">
				            <xsl:text>safe</xsl:text>
				        </xsl:attribute>
				    </xsl:when>

				    <xsl:otherwise>
				        <xsl:attribute name="maxage">
				            <xsl:text>0</xsl:text>
				        </xsl:attribute>
				    </xsl:otherwise>
				</xsl:choose>
			    </xsl:otherwise>
			</xsl:choose>
		    </xsl:when>
		</xsl:choose>
	    </xsl:if>

	    <xsl:if test="@prefetch">
		<xsl:variable name="fetchhint">
		    <xsl:choose>
			<xsl:when test="@prefetch='onload'">
			    <xsl:text>prefetch</xsl:text>
			</xsl:when>
		    </xsl:choose>

		    <xsl:choose>
			<xsl:when test="@prefetch='safe'">
			    <xsl:text>safe</xsl:text>
			</xsl:when>
		    </xsl:choose>

		    <xsl:choose>
			<xsl:when test="     @prefetch='streamed' and     $VXMLVersion='1.0'        ">
			    <xsl:text>stream</xsl:text>
			</xsl:when>
		    </xsl:choose>
		</xsl:variable>

		<xsl:if test="$fetchhint!=''">
		    <xsl:choose>
			<xsl:when test="name(..)='SimpleResult'">
			    <property name="audiofetchhint" value="{$fetchhint}"/>
			    <property name="documentfetchhint" value="{$fetchhint}"/>
			    <property name="grammarfetchhint" value="{$fetchhint}"/>
			    <property name="objectfetchhint" value="{$fetchhint}"/>
			    <property name="scriptfetchhint" value="{$fetchhint}"/>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:attribute name="fetchhint">
				<xsl:value-of select="$fetchhint"/>
			    </xsl:attribute>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:if>
	    </xsl:if>

	    <xsl:if test="@timeout">
		<xsl:choose>
		    <xsl:when test="name(..)='SimpleResult'">
			<property name="fetchtimeout">
			    <xsl:attribute name="value">
				<xsl:value-of select="@timeout"/>
				<xsl:if test="not(contains(@timeout,'s'))">
				    <xsl:text>ms</xsl:text>
				</xsl:if>
			    </xsl:attribute>
			</property>
		    </xsl:when>

		    <xsl:otherwise>
			<xsl:attribute name="fetchtimeout">
			    <xsl:value-of select="@timeout"/>
			    <xsl:if test="not(contains(@timeout,'s'))">
				<xsl:text>ms</xsl:text>
			    </xsl:if>
			</xsl:attribute>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:if>
	</xsl:for-each>
    </xsl:template>

    <xsl:template name="AddCSIMLCaching">
	<xsl:for-each select="   SimpleCache[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]      ">
	    <xsl:if test="@policy">
		<xsl:choose>
		    <xsl:when test="        (     (@policy='public') or     (@policy='private') or     (@policy='both')        ) and        $VXMLVersion='1.0'    ">
			<xsl:text> caching="fast"</xsl:text>
		    </xsl:when>

		    <xsl:when test="@policy='none'">
                        <xsl:choose>
                            <xsl:when test="$VXMLVersion='1.0'">
				<xsl:text> caching="safe"</xsl:text>
                            </xsl:when>

                            <xsl:otherwise>
				<xsl:text> maxage="0"</xsl:text>
                            </xsl:otherwise>
                        </xsl:choose>
		    </xsl:when>
		</xsl:choose>
	    </xsl:if>

	    <xsl:if test="@prefetch">
		<xsl:variable name="fetchhint">
		    <xsl:choose>
			<xsl:when test="@prefetch='onload'">
			    <xsl:text>prefetch</xsl:text>
			</xsl:when>
		    </xsl:choose>

		    <xsl:choose>
			<xsl:when test="@prefetch='safe'">
			    <xsl:text>safe</xsl:text>
			</xsl:when>
		    </xsl:choose>

		    <xsl:choose>
			<xsl:when test="     @prefetch='streamed' and     $VXMLVersion='1.0'        ">
			    <xsl:text>stream</xsl:text>
			</xsl:when>
		    </xsl:choose>
		</xsl:variable>

		<xsl:if test="$fetchhint!=''">
		    <xsl:text> fetchhint="</xsl:text>
                    <xsl:value-of select="$fetchhint"/>
		    <xsl:text>"</xsl:text>
		</xsl:if>
	    </xsl:if>

	    <xsl:if test="@timeout">
		<xsl:text> fetchtimeout="</xsl:text>
                <xsl:value-of select="@timeout"/>
                <xsl:if test="not(contains(@timeout,'s'))">
                    <xsl:text>ms</xsl:text>
                </xsl:if>
		<xsl:text>"</xsl:text>
	    </xsl:if>
	</xsl:for-each>
    </xsl:template>

    








    <xsl:template name="MakeScreech">
	<xsl:param name="type"/>

	<xsl:text>xxxxx</xsl:text><xsl:value-of select="$type"/><xsl:value-of select="generate-id(.)"/>
    </xsl:template>

    <xsl:template name="MakeId">
	<xsl:param name="type"/>

	<xsl:choose>
	    <xsl:when test="@id">
		<xsl:value-of select="@id"/>
	    </xsl:when>

	    <xsl:when test="@name">
		<xsl:value-of select="@name"/>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type"><xsl:value-of select="$type"/></xsl:with-param>
		</xsl:call-template>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="NextDialogId">
	<xsl:param name="type"/>

	<xsl:for-each select="   following-sibling::*[       self::SimpleText or       self::SimpleForm or       self::SimpleMenu or       self::SimpleImage or       self::SimpleTable   ][       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       position()=1   ]      ">
	    <xsl:call-template name="MakeId">
		<xsl:with-param name="type">
		    <xsl:value-of select="$type"/>
		</xsl:with-param>
	    </xsl:call-template>
	</xsl:for-each>
    </xsl:template>

    

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="lastActions"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="lastTextActions"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="globalDeclaration"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="flatten"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="handler"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="inMenu"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="hrefInMenu"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="phoneCall"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="lowerCase"/>

    <xsl:template match="*[(@modality or @deviceclass) and not(contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio'))]" mode="CSIML"/>

    

    <xsl:template match="/"> 
	<xsl:apply-templates select="//SimpleResult"/> 
    </xsl:template> 

    <xsl:template name="MakeGlobalizedVar">
        <xsl:param name="name"/>

	<var name="{$name}" expr="''"/>
    </xsl:template>

    <xsl:template match="      *[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @name      ]  " mode="globalDeclaration">
	<xsl:choose>
	    <xsl:when test="position()=1">
		<xsl:call-template name="MakeGlobalizedVar">
		    <xsl:with-param name="name" select="@name"/>
		</xsl:call-template>
	    </xsl:when>
	    <xsl:otherwise>
		<xsl:variable name="pos"><xsl:value-of select="position()-1"/></xsl:variable>
		<xsl:variable name="prev">
		    <xsl:for-each select="        //SimpleResult[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/SimpleContainer[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/SimpleForm[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/*[     self::SimpleFormItem or     self::SimpleFormSelect        ][     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ][     @name        ]    ">
			<xsl:sort select="@name" data-type="text" order="ascending"/>
			<xsl:if test="position()=$pos">
			    <xsl:value-of select="@name"/>
			</xsl:if>
		    </xsl:for-each>
		</xsl:variable>

		<xsl:if test="not(@name=$prev)">
		    <xsl:call-template name="MakeGlobalizedVar">
		        <xsl:with-param name="name" select="@name"/>
		    </xsl:call-template>
		</xsl:if>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="MakeGrammar">
	<xsl:param name="text"/>
	<xsl:param name="context"/>
	<xsl:param name="id"/>

        <xsl:call-template name="TextToGrammar">
            <xsl:with-param name="text" select="$text"/>
            <xsl:with-param name="context" select="$context"/>
            <xsl:with-param name="mode" select="'voice'"/>
            <xsl:with-param name="uid" select="concat('xxxxx',$id,generate-id(.))"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="TextToGrammar">
	<xsl:param name="text"/>
	<xsl:param name="context"/>
	<xsl:param name="mode"/>
	<xsl:param name="uid"/>

	<xsl:copy-of select="driver:TextToGrammar($driver,$text,$context,$mode,$uid)"/>
    </xsl:template>

    <xsl:template name="MakeGrammars">
	<xsl:param name="text"/>
	<xsl:param name="context"/>
	<xsl:param name="id"/>
	<xsl:param name="index"/>

	<xsl:choose>
	    <xsl:when test="contains($text,'|')">
	        <xsl:call-template name="MakeGrammar">
		    <xsl:with-param name="text" select="substring-before($text,'|')"/>
		    <xsl:with-param name="context" select="$context"/>
		    <xsl:with-param name="id" select="concat($id,string($index))"/>
		</xsl:call-template>

		<xsl:call-template name="MakeGrammars">
		    <xsl:with-param name="text" select="substring-after($text,'|')"/>
		    <xsl:with-param name="context" select="$context"/>
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="index" select="$index+1"/>
		</xsl:call-template>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:call-template name="MakeGrammar">
		    <xsl:with-param name="text" select="$text"/>
		    <xsl:with-param name="context" select="$context"/>
		    <xsl:with-param name="id" select="concat($id,string($index))"/>
		</xsl:call-template>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template name="InstallUniversals">
	<xsl:param name="universals"/>

        <xsl:if test="                 $universals='all' or                 contains($universals,'help')             ">
	    <link event="help">
                <xsl:call-template name="MakeGrammars">
                    <xsl:with-param name="text" select="$localUniversalHelp"/>
                    <xsl:with-param name="context" select="'link'"/>
                    <xsl:with-param name="id" select="'HelpUniversal'"/>
                    <xsl:with-param name="index" select="0"/>
                </xsl:call-template>
	    </link>
	</xsl:if>

        <xsl:if test="                 $universals='all' or                 contains($universals,'exit')             ">
	    <link event="exit">
                <xsl:call-template name="MakeGrammars">
                    <xsl:with-param name="text" select="$localUniversalExit"/>
                    <xsl:with-param name="context" select="'link'"/>
                    <xsl:with-param name="id" select="'ExitUniversal'"/>
                    <xsl:with-param name="index" select="0"/>
                </xsl:call-template>
	    </link>
	</xsl:if>

        <xsl:if test="                 $universals='all' or                 contains($universals,'cancel')             ">
	    <link event="cancel">
                <xsl:call-template name="MakeGrammars">
                    <xsl:with-param name="text" select="$localUniversalCancel"/>
                    <xsl:with-param name="context" select="'link'"/>
                    <xsl:with-param name="id" select="'CancelUniversal'"/>
                    <xsl:with-param name="index" select="0"/>
                </xsl:call-template>
	    </link>
	</xsl:if>

        <xsl:if test="                 $universals='all' or                 contains($universals,'main-menu')             ">
	    <link event="main-menu">
                <xsl:call-template name="MakeGrammars">
                    <xsl:with-param name="text" select="$localUniversalMainMenu"/>
                    <xsl:with-param name="context" select="'link'"/>
                    <xsl:with-param name="id" select="'MainMenuUniversal'"/>
                    <xsl:with-param name="index" select="0"/>
                </xsl:call-template>
	    </link>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="SimpleResult[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<vxml>
	    <xsl:attribute name="version">
		<xsl:value-of select="$VXMLVersion"/>
	    </xsl:attribute>

	    <xsl:if test="@base">
		<xsl:attribute name="base">
		    <xsl:value-of select="@base"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@lang">
		<xsl:choose>
		    <xsl:when test="$VXMLVersion='1.0'">
			<xsl:attribute name="lang">
			    <xsl:value-of select="@lang"/>
			</xsl:attribute>
		    </xsl:when>

		    <xsl:otherwise>
			<xsl:attribute name="xml:lang">
			    <xsl:value-of select="@lang"/>
			</xsl:attribute>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:if>

	    <xsl:if test="@application">
		<xsl:attribute name="application">
		    <xsl:value-of select="@application"/>
		</xsl:attribute>
	    </xsl:if>

            <xsl:if test="$VXMLVersion!='1.0'">
                <xsl:attribute name="xmlns">
                    <xsl:text>http://www.w3.org/2001/vxml</xsl:text>
                </xsl:attribute>
            </xsl:if>

	    

	    <xsl:comment>
	    Driver class: <xsl:value-of select="$DriverClass"/>
	    VoiceXML base transformer version: 2.7
	    </xsl:comment>

	    




	    

	    <var name="xxxxxCallBack"/>

	    

	    <xsl:apply-templates select="       SimpleContainer[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/SimpleForm[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/*[    self::SimpleFormItem or    self::SimpleFormSelect       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ][    @name       ]   " mode="globalDeclaration">
		<xsl:sort select="@name" data-type="text" order="ascending"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="AddCaching"/>

	    

	    <property name="universals" value="none"/>

	    

	    <xsl:apply-templates select="       SimpleMeta |       SimpleProperty   "/>

	    <xsl:apply-templates select="SimpleBind">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="''"/>
	    </xsl:apply-templates>
	    <xsl:call-template name="ProcessLinkActions">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="''"/>
	    </xsl:call-template>
	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="''"/>
	    </xsl:call-template>

	    

	    <xsl:variable name="globalUniversals">
	        <xsl:call-template name="GetGlobalProperty">
		    <xsl:with-param name="property" select="'universals'"/>
		</xsl:call-template>
	    </xsl:variable>

	    <xsl:choose>
	        <xsl:when test="$globalUniversals=''">
	            <xsl:call-template name="InstallUniversals">
		        <xsl:with-param name="universals" select="'all'"/>
		    </xsl:call-template>
		</xsl:when>

		<xsl:otherwise>
	            <xsl:call-template name="InstallUniversals">
		        <xsl:with-param name="universals" select="$globalUniversals"/>
		    </xsl:call-template>
		</xsl:otherwise>
	    </xsl:choose>

            <catch event="main-menu">
	        <goto next="___REQUEST_NAME__?___SESSION__"/>
            </catch>

	    

	    <catch event="noinput">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localNoInput"/>
		    <xsl:value-of select="$space"/>
		</prompt>
	    </catch>

	    <catch event="nomatch">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localNoMatch"/>
		    <xsl:value-of select="$space"/>
		    
		</prompt>
	    </catch>

	    <catch event="nomatch" count="7">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localTryLater"/>
		    <xsl:value-of select="$space"/>
		    
		</prompt>
	    </catch>

	    <catch event="cancel">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localReturning"/>
		    <xsl:value-of select="$space"/>
		</prompt>
		<throw event="main-menu"/>
	    </catch>

	    <catch event="exit">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localGoodbye"/>
		    <xsl:value-of select="'. '"/>
		</prompt>
		<exit/>
	    </catch>

	    <catch event="error.badfetch">
	        <prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localPageNotFound"/>
		    <xsl:value-of select="'. '"/>
		    <xsl:value-of select="$localReturning"/>
		    <xsl:value-of select="$space"/>
		</prompt>
		<throw event="main-menu"/>
	    </catch>

	    <catch event="error.unsupported.format">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localInvalidFormat"/>
		    <xsl:value-of select="'. '"/>
		    <xsl:value-of select="$localReturning"/>
		    <xsl:value-of select="$space"/>
		</prompt>
		<throw event="main-menu"/>
	    </catch>

	    <catch event="error.semantic">
		<prompt>
		    <xsl:value-of select="$space"/>
		    <xsl:value-of select="$localSemanticError"/>
		    <xsl:value-of select="'. '"/>
		    <xsl:value-of select="$localReturning"/>
		    <xsl:value-of select="$space"/>
		</prompt>
		<throw event="main-menu"/>
	    </catch>

	    <xsl:apply-templates select="SimpleContainer"/>

	    

	    <xsl:apply-templates select="." mode="phoneCall"/>

	    

	    <xsl:if test="       SimpleContainer[    not(@deviceclass) or    contains(@deviceclass,'voice')       ]/SimpleForm[    not(@deviceclass) or    contains(@deviceclass,'voice')       ]/SimpleFormItem[    not(@deviceclass) or    contains(@deviceclass,'voice')       ][    @voicetype='literal' or    @type='literal' or    (        not(            @voicetype and            (                (@voicetype='none') or                (@voicetype='boolean') or                (@voicetype='date') or                (@voicetype='digits') or                (@voicetype='currency') or                (@voicetype='number') or                (@voicetype='phone') or                (@voicetype='time') or                (@voicetype='hidden') or                (@voicetype='audio') or                (@voicetype='transfer')            )        ) and        not(            @type and            (                (@type='none') or                (@type='boolean') or                (@type='date') or                (@type='digits') or                (@type='currency') or                (@type='number') or                (@type='phone') or                (@type='time') or                (@type='hidden') or                (@type='audio') or                (@type='transfer') or                (@type='file')            )        ) and        not(                   SimpleGrammar or            SimpleDTMF or            @displaymode='hidden' or            @slot        )    )       ]   ">
		<form id="xxxxxLiteralSubdialog">
		    <var name="chars" expr="''"/>

		    <link event="xxxxxComplete">
			<xsl:call-template name="MakeGrammar">
			    <xsl:with-param name="text" select="$localComplete"/>
			    <xsl:with-param name="context" select="'link'"/>
			    <xsl:with-param name="id" select="'Complete'"/>
			</xsl:call-template>
		    </link>

		    <catch event="xxxxxComplete">
			<return namelist="chars"/>
		    </catch>

		    <catch event="cancel">
			<return event="cancel"/>
		    </catch>

		    <link event="xxxxxDelete">
			<xsl:call-template name="MakeGrammar">
			    <xsl:with-param name="text" select="$localDelete"/>
			    <xsl:with-param name="context" select="'link'"/>
			    <xsl:with-param name="id" select="'Delete'"/>
			</xsl:call-template>
		    </link>

		    <catch event="xxxxxDelete">
			<script>
			    
			    function deleteLetter(inputString)
			    {
				var re;
				var newString;

				re = /(.*).$/g;
				newString = inputString.replace(re, "$1");
				return newString;
			    }
			    
			</script>

			<assign name="chars" expr="deleteLetter(chars)"/>

			<prompt>
			    <xsl:value-of select="$localDeleting"/>
			    <xsl:value-of select="'. '"/>
			</prompt>

			<reprompt/>
		    </catch>

		    <link event="xxxxxSofar">
			<xsl:call-template name="MakeGrammar">
			    <xsl:with-param name="text" select="$localStringsofar"/>
			    <xsl:with-param name="context" select="'link'"/>
			    <xsl:with-param name="id" select="'StringSoFar'"/>
			</xsl:call-template>
		    </link>

		    <catch event="xxxxxSofar">
			<script>
			    function separateString(inputString) 
			    {
				var re;
				var newString;

				newString = inputString.toString();

				re = /\s/g;
				newString = newString.replace(re, "S");

				re = /\./g;
				newString = newString.replace(re, "D");

				re = /(.)/g;
				newString = newString.replace(re, "$1. ");

				re = /S/g;
				newString = newString.replace(re, "<xsl:value-of select="$localSpace"/>");

				re = /D/g;
				newString = newString.replace(re, "<xsl:value-of select="$localDot"/>");

				re = /-/g;
				newString = newString.replace(re, "<xsl:value-of select="$localDash"/>");

				re = /\//g;
				newString = newString.replace(re, "<xsl:value-of select="$localSlash"/>");

				re = /:/g;
				newString = newString.replace(re, "<xsl:value-of select="$localColon"/>");

				re = /,/g;
				newString = newString.replace(re, "<xsl:value-of select="$localComma"/>");

				return newString;
			    }
			</script>

			<prompt>
			    <xsl:value-of select="$localYourstring"/>
			    <xsl:value-of select="$space"/>
			    <value expr="separateString(chars)"/>
			    <break size="small"/>
			    
			</prompt>
			<reprompt/>
		    </catch>

		    <link event="xxxxxMorehelp">
			<xsl:call-template name="MakeGrammar">
			    <xsl:with-param name="text" select="$localMorehelp"/>
			    <xsl:with-param name="context" select="'link'"/>
			    <xsl:with-param name="id" select="'MoreHelp'"/>
			</xsl:call-template>
		    </link>

		    <catch event="xxxxxMorehelp">
			<prompt>
			    <xsl:value-of select="$localSayalphanum"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localForpunc"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localSpace"/>
			    <break size="small"/>
			    
			    <xsl:value-of select="$localComma"/>
			    <break size="small"/>
			    
			    <xsl:value-of select="$localDash"/>
			    <break size="small"/>
			    
			    <xsl:value-of select="$localSlash"/>
			    <break size="small"/>
			    
			    <xsl:value-of select="$localColon"/>
			    <break size="small"/>
			    
			    <xsl:value-of select="$localDot"/>
			    
			    <break size="small"/>
			    <xsl:value-of select="$localPeriod"/>
			    
			    <break size="small"/>
			    <xsl:value-of select="$localOr"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localHyphen"/>
			    <xsl:value-of select="'.  '"/>
			    <xsl:value-of select="$localTohear"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localDeleteprev"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localTofinish"/>
			</prompt>
			<reprompt/>
		    </catch>

		    <catch event="help">
			<prompt>
			    <xsl:value-of select="$localSaychar"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localDeleteprev"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localTofinish"/>
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localFormorehelp"/>
			</prompt>

			<reprompt/>
		    </catch>

		    <field name="literal">
			<option value="a">a</option>
			<option value="a">alpha</option>
			<option value="b">b</option>
			<option value="b">bravo</option>
			<option value="c">c</option>
			<option value="c">charlie</option>
			<option value="d">d</option>
			<option value="d">delta</option>
			<option value="e">e</option>
			<option value="e">echo</option>
			<option value="f">f</option>
			<option value="f">foxtrot</option>
			<option value="g">g</option>
			<option value="g">golf</option>
			<option value="h">h</option>
			<option value="h">hotel</option>
			<option value="i">i</option>
			<option value="i">india</option>
			<option value="j">j</option>
			<option value="j">juliet</option>
			<option value="k">k</option>
			<option value="k">kilo</option>
			<option value="l">l</option>
			<option value="l">lima</option>
			<option value="m">m</option>
			<option value="m">mike</option>
			<option value="n">n</option>
			<option value="n">november</option>
			<option value="o">o</option>
			<option value="o">oscar</option>
			<option value="p">p</option>
			<option value="p">papa</option>
			<option value="q">q</option>
			<option value="q">quebec</option>
			<option value="r">r</option>
			<option value="r">romeo</option>
			<option value="s">s</option>
			<option value="s">sierra</option>
			<option value="t">t</option>
			<option value="t">tango</option>
			<option value="u">u</option>
			<option value="u">uniform</option>
			<option value="v">v</option>
			<option value="v">victor</option>
			<option value="w">w</option>
			<option value="w">whiskey</option>
			<option value="x">x</option>
			<option value="x">x ray</option>
			<option value="y">y</option>
			<option value="y">yankee</option>
			<option value="z">z</option>
			<option value="z">zulu</option>
			<option value="space"><xsl:value-of select="$localSpace"/></option>
			<option value="comma"><xsl:value-of select="$localComma"/></option>
			<option value="dash"><xsl:value-of select="$localDash"/></option>
			<option value="slash"><xsl:value-of select="$localSlash"/></option>
			<option value="colon"><xsl:value-of select="$localColon"/></option>
			<option value="dot"><xsl:value-of select="$localDot"/></option>
			<option value="period"><xsl:value-of select="$localPeriod"/></option>
			<option value="hyphen"><xsl:value-of select="$localHyphen"/></option>
			<option value="zero"><xsl:value-of select="$localZero"/></option>
			<option value="one"><xsl:value-of select="$localOne"/></option>
			<option value="two"><xsl:value-of select="$localTwo"/></option>
			<option value="three"><xsl:value-of select="$localThree"/></option>
			<option value="four"><xsl:value-of select="$localFour"/></option>
			<option value="five"><xsl:value-of select="$localFive"/></option>
			<option value="six"><xsl:value-of select="$localSix"/></option>
			<option value="seven"><xsl:value-of select="$localSeven"/></option>
			<option value="eight"><xsl:value-of select="$localEight"/></option>
			<option value="nine"><xsl:value-of select="$localNine"/></option>

			<xsl:choose>
			    <xsl:when test="$VXMLVersion='1.0'">
				<dtmf src="builtin:dtmf/digits"/>
			    </xsl:when>

			    <xsl:otherwise>
				<grammar mode="dtmf" src="builtin:dtmf/digits"/>
			    </xsl:otherwise>
			</xsl:choose>

			<filled>
			    <script>
				function replaceLetter(inputString)
				{
				    var newString;
				    var re;

				    newString = inputString.toString();

				    re = /\s/g;
				    newString = newString.replace(re, "");

				    re = /^2$/g;
				    newString = newString.replace(re, "a");
				    re = /^22$/g;
				    newString = newString.replace(re, "b");
				    re = /^222$/g;
				    newString = newString.replace(re, "c");
				    re = /^3$/g;
				    newString = newString.replace(re, "d");
				    re = /^33$/g;
				    newString = newString.replace(re, "e");
				    re = /^333$/g;
				    newString = newString.replace(re, "f");
				    re = /^4$/g;
				    newString = newString.replace(re, "g");
				    re = /^44$/g;
				    newString = newString.replace(re, "h");
				    re = /^444$/g;
				    newString = newString.replace(re, "i");
				    re = /^5$/g;
				    newString = newString.replace(re, "j");
				    re = /^55$/g;
				    newString = newString.replace(re, "k");
				    re = /^555$/g;
				    newString = newString.replace(re, "l");
				    re = /^6$/g;
				    newString = newString.replace(re, "m");
				    re = /^66$/g;
				    newString = newString.replace(re, "n");
				    re = /^666$/g;
				    newString = newString.replace(re, "o");
				    re = /^7$/g;
				    newString = newString.replace(re, "p");
				    re = /^77$/g;
				    newString = newString.replace(re, "q");
				    re = /^777$/g;
				    newString = newString.replace(re, "r");
				    re = /^7777$/g;
				    newString = newString.replace(re, "s");
				    re = /^8$/g;
				    newString = newString.replace(re, "t");
				    re = /^88$/g;
				    newString = newString.replace(re, "u");
				    re = /^888$/g;
				    newString = newString.replace(re, "v");
				    re = /^9$/g;
				    newString = newString.replace(re, "w");
				    re = /^99$/g;
				    newString = newString.replace(re, "x");
				    re = /^999$/g;
				    newString = newString.replace(re, "y");
				    re = /^9999$/g;
				    newString = newString.replace(re, "z");

				    re = /^zero$/g;
				    newString = newString.replace(re, "0");
				    re = /^one$/g;
				    newString = newString.replace(re, "1");
				    re = /^two$/g;
				    newString = newString.replace(re, "2");
				    re = /^three$/g;
				    newString = newString.replace(re, "3");
				    re = /^four$/g;
				    newString = newString.replace(re, "4");
				    re = /^five$/g;
				    newString = newString.replace(re, "5");
				    re = /^six$/g;
				    newString = newString.replace(re, "6");
				    re = /^seven$/g;
				    newString = newString.replace(re, "7");
				    re = /^eight$/g;
				    newString = newString.replace(re, "8");
				    re = /^nine$/g;
				    newString = newString.replace(re, "9");
				    re = /^colon$/g;
				    newString = newString.replace(re, ":");
				    re = /^comma$/g;
				    newString = newString.replace(re, ",");
				    re = /^dot$/g;
				    newString = newString.replace(re, ".");
				    re = /^hyphen$/g;
				    newString = newString.replace(re, "-");
				    re = /^dash$/g;
				    newString = newString.replace(re, "-");
				    re = /^slash$/g;
				    newString = newString.replace(re, "/");
				    re = /^period$/g;
				    newString = newString.replace(re, ".");
				    re = /^space$/g;
				    newString = newString.replace(re, " ");
				    re = /^alpha$/g;
				    newString = newString.replace(re, "a");
				    re = /^bravo$/g;
				    newString = newString.replace(re, "b");
				    re = /^charlie$/g;
				    newString = newString.replace(re, "c");
				    re = /^delta$/g;
				    newString = newString.replace(re, "d");
				    re = /^echo$/g;
				    newString = newString.replace(re, "e");
				    re = /^foxtrot$/g;
				    newString = newString.replace(re, "f");
				    re = /^golf$/g;
				    newString = newString.replace(re, "g");
				    re = /^hotel$/g;
				    newString = newString.replace(re, "h");
				    re = /^india$/g;
				    newString = newString.replace(re, "i");
				    re = /^juliet$/g;
				    newString = newString.replace(re, "j");
				    re = /^kilo$/g;
				    newString = newString.replace(re, "k");
				    re = /^lima$/g;
				    newString = newString.replace(re, "l");
				    re = /^mike$/g;
				    newString = newString.replace(re, "m");
				    re = /^november$/g;
				    newString = newString.replace(re, "n");
				    re = /^oscar$/g;
				    newString = newString.replace(re, "o");
				    re = /^papa$/g;
				    newString = newString.replace(re, "p");
				    re = /^quebec$/g;
				    newString = newString.replace(re, "q");
				    re = /^romeo$/g;
				    newString = newString.replace(re, "r");
				    re = /^sierra$/g;
				    newString = newString.replace(re, "s");
				    re = /^tango$/g;
				    newString = newString.replace(re, "t");
				    re = /^uniform$/g;
				    newString = newString.replace(re, "u");
				    re = /^victor$/g;
				    newString = newString.replace(re, "v");
				    re = /^whiskey$/g;
				    newString = newString.replace(re, "w");
				    re = /^xray$/g;
				    newString = newString.replace(re, "x");
				    re = /^yankee$/g;
				    newString = newString.replace(re, "y");
				    re = /^zulu$/g;
				    newString = newString.replace(re, "z");

				    <xsl:text>if (newString.length > 1) newString = "";</xsl:text>

				    return newString;
				}
			    </script>

			    <assign name="literal" expr="replaceLetter(literal)"/>

			    <assign name="chars" expr="chars.toString().concat(literal.toString())"/>

			    <if cond="literal=='a'">
				<prompt>
				    A.
				</prompt>
			    <elseif cond="literal=='b'"/>
				<prompt>
				    B.
				</prompt>
			    <elseif cond="literal=='c'"/>
				<prompt>
				    C.
				</prompt>
			    <elseif cond="literal=='d'"/>
				<prompt>
				    D.
				</prompt>
			    <elseif cond="literal=='e'"/>
				<prompt>
				    E.
				</prompt>
			    <elseif cond="literal=='f'"/>
				<prompt>
				    F.
				</prompt>
			    <elseif cond="literal=='g'"/>
				<prompt>
				    G.
				</prompt>
			    <elseif cond="literal=='h'"/>
				<prompt>
				    H.
				</prompt>
			    <elseif cond="literal=='i'"/>
				<prompt>
				    I.
				</prompt>
			    <elseif cond="literal=='j'"/>
				<prompt>
				    J.
				</prompt>
			    <elseif cond="literal=='k'"/>
				<prompt>
				    K.
				</prompt>
			    <elseif cond="literal=='l'"/>
				<prompt>
				    L.
				</prompt>
			    <elseif cond="literal=='m'"/>
				<prompt>
				    M.
				</prompt>
			    <elseif cond="literal=='n'"/>
				<prompt>
				    N.
				</prompt>
			    <elseif cond="literal=='o'"/>
				<prompt>
				    O.
				</prompt>
			    <elseif cond="literal=='p'"/>
				<prompt>
				    P.
				</prompt>
			    <elseif cond="literal=='q'"/>
				<prompt>
				    Q.
				</prompt>
			    <elseif cond="literal=='r'"/>
				<prompt>
				    R.
				</prompt>
			    <elseif cond="literal=='s'"/>
				<prompt>
				    S.
				</prompt>
			    <elseif cond="literal=='t'"/>
				<prompt>
				    T.
				</prompt>
			    <elseif cond="literal=='u'"/>
				<prompt>
				    U.
				</prompt>
			    <elseif cond="literal=='v'"/>
				<prompt>
				    V.
				</prompt>
			    <elseif cond="literal=='w'"/>
				<prompt>
				    W.
				</prompt>
			    <elseif cond="literal=='x'"/>
				<prompt>
				    X.
				</prompt>
			    <elseif cond="literal=='y'"/>
				<prompt>
				    Y.
				</prompt>
			    <elseif cond="literal=='z'"/>
				<prompt>
				    Z.
				</prompt>
			    <elseif cond="literal==' '"/>
				<prompt>
				    <xsl:value-of select="$localSpace"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal==','"/>
				<prompt>
				    <xsl:value-of select="$localComma"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='-'"/>
				<prompt>
				    <xsl:value-of select="$localDash"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='/'"/>
				<prompt>
				    <xsl:value-of select="$localSlash"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal==':'"/>
				<prompt>
				    <xsl:value-of select="$localColon"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='.'"/>
				<prompt>
				    <xsl:value-of select="$localDot"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='1'"/>
				<prompt>
				    <xsl:value-of select="$localOne"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='2'"/>
				<prompt>
				    <xsl:value-of select="$localTwo"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='3'"/>
				<prompt>
				    <xsl:value-of select="$localThree"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='4'"/>
				<prompt>
				    <xsl:value-of select="$localFour"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='5'"/>
				<prompt>
				    <xsl:value-of select="$localFive"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='6'"/>
				<prompt>
				    <xsl:value-of select="$localSix"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='7'"/>
				<prompt>
				    <xsl:value-of select="$localSeven"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='8'"/>
				<prompt>
				    <xsl:value-of select="$localEight"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='9'"/>
				<prompt>
				    <xsl:value-of select="$localNine"/>
			            <break size="small"/>
				    
				</prompt>
			    <elseif cond="literal=='0'"/>
				<prompt>
				    <xsl:value-of select="$localZero"/>
			            <break size="small"/>
				    
				</prompt>
			    <else/>
				<prompt>
				    <value expr="literal"/>
			            <break size="small"/>
				</prompt>
			    </if>

			    <clear namelist="literal"/>
			</filled>
		    </field>
		</form>
	    </xsl:if>
	</vxml>
    </xsl:template>

    

    <xsl:template match="*[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]" mode="phoneCall">
	<xsl:if test="   name(.)='Action' or   name(.)='SimpleAction' or   name(.)='SimpleMenuItem' or   name(.)='SimpleCatch' or   name(.)='SimpleHelp' or   name(.)='SimpleGo' or   name(.)='SimpleHref'      ">
	    <xsl:choose>
		<xsl:when test="@number">
		    <form>
			<xsl:attribute name="id">
			    <xsl:call-template name="MakeId">
				<xsl:with-param name="type">CallTo</xsl:with-param>
			    </xsl:call-template>
			</xsl:attribute>

			<transfer bridge="true" name="xxxxxTransferDummyVar" dest="{driver:destURI($driver,concat('tel:+',@name))}">
			    <xsl:if test="@connecttimeout">
			        <xsl:attribute name="connecttimeout">
				    <xsl:value-of select="@connecttimeout"/>
				    <xsl:if test="not(contains(@connecttimeout,'s'))">
				        <xsl:text>ms</xsl:text>
				    </xsl:if>
			        </xsl:attribute>
			    </xsl:if>

			    <filled>
				

				<goto expr="'#'+xxxxxCallBack"/>
			    </filled>
			</transfer>
		    </form>
		</xsl:when>

		<xsl:when test="    starts-with(@intarget,'callto:') or    starts-with(@static_target,'callto:') or    starts-with(@target,'callto:') or    starts-with(@intarget,'tel:') or    starts-with(@static_target,'tel:') or    starts-with(@target,'tel:') or    starts-with(@intarget,'phone://') or    starts-with(@static_target,'phone://') or    starts-with(@target,'phone://')       ">
		    <form>
			<xsl:attribute name="id">
			    <xsl:call-template name="MakeId">
				<xsl:with-param name="type">CallTo</xsl:with-param>
			    </xsl:call-template>
			</xsl:attribute>

			<xsl:variable name="number">
			    <xsl:choose>
				<xsl:when test="starts-with(@intarget,'callto://')">
				    <xsl:value-of select="substring(@intarget,10)"/>
				</xsl:when>

				<xsl:when test="starts-with(@intarget,'callto:')">
				    <xsl:value-of select="substring(@intarget,8)"/>
				</xsl:when>

				<xsl:when test="starts-with(@static_target,'callto://')">
				    <xsl:value-of select="substring(@static_target,10)"/>
				</xsl:when>

				<xsl:when test="starts-with(@static_target,'callto:')">
				    <xsl:value-of select="substring(@static_target,8)"/>
				</xsl:when>

				<xsl:when test="starts-with(@target,'callto://')">
				    <xsl:value-of select="substring(@target,10)"/>
				</xsl:when>

				<xsl:when test="starts-with(@target,'callto:')">
				    <xsl:value-of select="substring(@target,8)"/>
				</xsl:when>
			    </xsl:choose>
			</xsl:variable>

			<xsl:variable name="dest">
			    <xsl:choose>
			        <xsl:when test="$number!=''">
			            <xsl:value-of select="driver:destURI($driver,concat('tel:+',$number))"/>
			        </xsl:when>

                                <xsl:when test="starts-with(@intarget,'tel:')">
                                    <xsl:value-of select="          driver:destURI($driver,@intarget)      "/>
                                </xsl:when>

                                <xsl:when test="starts-with(@intarget,'phone://')">
                                    <xsl:value-of select="driver:destURI($driver,concat('tel:+',substring(@intarget,8)))"/>
                                </xsl:when>

                                <xsl:when test="             starts-with(@static_target,'tel:')         ">
                                    <xsl:value-of select="driver:destURI($driver,@static_target)"/>
                                </xsl:when>

                                <xsl:when test="             starts-with(@static_target,'phone://')         ">
                                    <xsl:value-of select="driver:destURI($driver,concat('tel:+',substring(@static_target,8)))"/>
                                </xsl:when>

                                <xsl:when test="             starts-with(@target,'tel:')         ">
                                    <xsl:value-of select="driver:destURI($driver,@target)"/>
                                </xsl:when>

                                <xsl:when test="             starts-with(@target,'phone://')         ">
                                    <xsl:value-of select="driver:destURI($driver,concat('tel:+',substring(@target,8)))"/>
                                </xsl:when>
			    </xsl:choose>
			</xsl:variable>

			<transfer bridge="true" name="xxxxxTransferDummyVar" dest="{$dest}">
			    <filled>
				

				<goto expr="'#'+xxxxxCallBack"/>
			    </filled>
			</transfer>
		    </form>
		</xsl:when>
	    </xsl:choose>
	</xsl:if>

	<xsl:apply-templates select="*" mode="phoneCall"/>
    </xsl:template>

    

    <xsl:template match="SimpleContainer[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">

	

	<xsl:variable name="containerPos">
	    <xsl:value-of select="position()"/>
	</xsl:variable>

	<xsl:variable name="first">
	    <xsl:for-each select="       *[    self::SimpleText or    self::SimpleForm or    self::SimpleMenu or    self::SimpleImage or    self::SimpleTable       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ][    position()=1       ]   ">
		<xsl:call-template name="MakeId">
		    <xsl:with-param name="type">Dialog</xsl:with-param>
		</xsl:call-template>
	    </xsl:for-each>
	</xsl:variable>

	

	<xsl:if test="@id or @name">
	    <xsl:variable name="id">
		<xsl:call-template name="MakeId">
		    <xsl:with-param name="type">Container</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <form id="{$id}">
		

		<xsl:apply-templates select="SimpleBind">
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
		<xsl:call-template name="ProcessLinkActions">
		    <xsl:with-param name="formTarget" select="''"/>
		    <xsl:with-param name="formLocalInputs" select="''"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>
		<xsl:call-template name="ProcessCatchs">
		    <xsl:with-param name="formTarget" select="''"/>
		    <xsl:with-param name="formLocalInputs" select="''"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>

		

		<xsl:apply-templates select="SimpleTitle">
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>

		<xsl:if test="$first!=''">
		    <block>
			<goto next="#{$first}"/>
		    </block>
		</xsl:if>
	    </form>
	</xsl:if>

	<xsl:apply-templates select="   *[       self::SimpleText or       self::SimpleForm or       self::SimpleMenu or       self::SimpleImage or       self::SimpleTable   ]      ">
	    <xsl:with-param name="containerPos" select="$containerPos"/>
	</xsl:apply-templates>
    </xsl:template>

    <xsl:template name="AddTimer">
	<xsl:param name="containerPos"/>

	

	<xsl:if test="   position()=1 and   name(..)='SimpleContainer' and   $containerPos=1      ">
	    <xsl:apply-templates select="../../SimpleTimer"/>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="SimpleText[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="containerPos"/>

	

	<xsl:variable name="wait">
	    <xsl:choose>
		<xsl:when test="@wait='false'">
		    <xsl:text>false</xsl:text>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:text>true</xsl:text>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	

	<xsl:variable name="acceptLinkCount">
	    <xsl:value-of select="       count(    *[        self::Action or        self::SimpleAction    ][        @type='continue' or        @type='accept' or        @type='ACCEPT'    ][        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        not(@mimetype) or        contains($acceptedMIMETypes,concat($space,@mimetype,$space))    ][        @dtmf or        @label or        @voicelabel or        count(SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')])!=0 or        count(SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')])!=0    ]       ) +       count(    SimpleBind[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        count(     SimpleMatch[         not(@modality or @deviceclass) or         contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')     ]/     SimpleFinish[         not(@modality or @deviceclass) or         contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')     ]        )!=0    ]       )   "/>
	</xsl:variable>

	

	<xsl:variable name="userSelectableBindCount">
	    <xsl:value-of select="       count(    *[        self::Action or        self::SimpleAction    ][        @type and        not(     @type='help' or     @type='HELP' or     @type='noinput' or     @type='NOINPUT' or     @type='nospeech' or     @type='NOSPEECH' or     @type='nomatch' or     @type='NOMATCH' or     @type='anyerror' or     @type='ANYERROR' or     @type='error' or     @type='ERROR' or     @type='cancel' or     @type='CANCEL' or     @type='badnext' or     @type='BADNEXT' or     @type='prev' or     @type='PREV' or     @type='exit' or     @type='EXIT'        )    ][        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        @dtmf or        @label or        @voicelabel or        SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or        SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]    ]       ) +       count(    SimpleBind[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/*[     self::SimpleGrammar or     self::SimpleDTMF        ][     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    ]       )   "/>
	</xsl:variable>

	

	<xsl:variable name="okCount">
	    <xsl:choose>
		<xsl:when test="    $acceptLinkCount=0 and    position()!=last() and    $wait='true'       ">
		    <xsl:text>1</xsl:text>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:text>0</xsl:text>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	<xsl:variable name="preLabelCount">
	    <xsl:call-template name="LabelCount"/>
	</xsl:variable>

	<xsl:variable name="labelCount">
	    <xsl:value-of select="$preLabelCount+$okCount"/>
	</xsl:variable>

	<xsl:variable name="id">
	    <xsl:call-template name="MakeId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:variable name="next">
	    <xsl:call-template name="NextDialogId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<form id="{$id}">
	    <xsl:if test="@scope">
		<xsl:attribute name="scope">
		    <xsl:value-of select="@scope"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:apply-templates select="SimpleBind">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:call-template name="ProcessLinkActions">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="       SimpleTextItem |       SimpleTitle   " mode="handler">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="../SimpleBind">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessParentLinksAndCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    

	    

	    <xsl:if test="$labelCount != 0">
		<catch event="help">
		    <prompt>
			<xsl:value-of select="$space"/>
			<xsl:value-of select="$localMaySay"/>
			<xsl:value-of select="$space"/>
			<xsl:call-template name="GenerateActionLabels">
			    <xsl:with-param name="okCount" select="$okCount"/>
			</xsl:call-template>
		        <break size="small"/>
			
		    </prompt>
		</catch>
	    </xsl:if>

	    <xsl:if test="$labelCount!=0 and $wait='true'">

		

		<catch event="noinput">
		    <prompt>
			<xsl:value-of select="$space"/>
			<xsl:value-of select="$localMaySay"/>
			<xsl:value-of select="$space"/>
			<xsl:call-template name="GenerateActionLabels">
			    <xsl:with-param name="okCount" select="$okCount"/>
			</xsl:call-template>
		        <break size="small"/>
			
		    </prompt>
		</catch>

		<catch event="nomatch">
		    <prompt>
			<xsl:value-of select="$space"/>
			<xsl:value-of select="$localMaySay"/>
			<xsl:value-of select="$space"/>
			<xsl:call-template name="GenerateActionLabels">
			    <xsl:with-param name="okCount" select="$okCount"/>
			</xsl:call-template>
		        <break size="small"/>
			
		    </prompt>
		</catch>

	    </xsl:if>

	    

	    <xsl:if test="$okCount!=0">
		<link next="#{$next}">
		    <xsl:call-template name="MakeGrammar">
			<xsl:with-param name="text" select="$localOK"/>
			<xsl:with-param name="context" select="'link'"/>
			<xsl:with-param name="id" select="'OK'"/>
		    </xsl:call-template>
		</link>
	    </xsl:if>

	    

	    <xsl:variable name="titleDummyVar">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">TitleDummyVar</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <xsl:choose>
		<xsl:when test="@voicetitle and @voicetitle=''"/>

		<xsl:when test="@voicetitle">
		    <field name="{$titleDummyVar}">
			<catch event="noinput">
			    <assign name="{$titleDummyVar}" expr="''"/>
			    <reprompt/>
			</catch>

			<prompt timeout="50ms">
			    <xsl:value-of select="@voicetitle"/>
			    
			</prompt>
		    </field>
		</xsl:when>

		<xsl:when test="@title">
		    <field name="{$titleDummyVar}">
			<catch event="noinput">
			    <assign name="{$titleDummyVar}" expr="''"/>
			    <reprompt/>
			</catch>

			<prompt timeout="50ms">
			    <xsl:value-of select="@title"/>
			    
			</prompt>
		    </field>
		</xsl:when>
	    </xsl:choose>

	    <xsl:apply-templates select="       SimpleTextItem |       SimpleImage |       SimpleTitle   ">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:if test="$okCount!=0">
		<xsl:variable name="OKDummyVar">
		    <xsl:call-template name="MakeScreech">
			<xsl:with-param name="type">OKDummyVar</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<field name="{$OKDummyVar}">
		    <catch event="noinput">
			<assign name="{$OKDummyVar}" expr="''"/>
			<reprompt/>
		    </catch>

		    <prompt timeout="50ms"><xsl:value-of select="translate($localOK,'abcdefghijklmnopqrstuvwxyz','ABCDEFGHIJKLMNOPQRSTUVWXYZ')"/>?</prompt>
		</field>
	    </xsl:if>

	    

	    <xsl:call-template name="AddTimer">
		<xsl:with-param name="containerPos" select="$containerPos"/>
	    </xsl:call-template>

	    

	    <xsl:choose>
		<xsl:when test="($userSelectableBindCount+$okCount)!=0 and $wait='true'">

		    

		    <field name="xxxxxDummyField1">
		        <prompt>
			    <xsl:call-template name="MakeBreak">
			        <xsl:with-param name="msecs" select="50"/>
			    </xsl:call-template>
			</prompt>
			<filled>
			    <clear namelist="xxxxxDummyField1"/>
			</filled>
		    </field>
		</xsl:when>

		

		<xsl:otherwise>

		    

		    <xsl:apply-templates select="        *[     self::Action or     self::SimpleAction        ][     @type='continue' or     @type='accept' or     @type='ACCEPT'        ] |        SimpleBind[     SimpleMatch[         not(@modality or @deviceclass) or         contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')     ]/SimpleFinish[         not(@modality or @deviceclass) or         contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')     ]        ]    " mode="lastTextActions">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:apply-templates>

		    <xsl:if test="position()!=last()">
			

			<block>
			    <goto next="#{$next}"/>
			</block>
		    </xsl:if>

		    <xsl:if test="$wait='true'">
			

			<field name="xxxxxDummyField2">
			    <xsl:value-of select="$space"/>
			    <xsl:value-of select="$localDeadEnd"/>
			    <xsl:value-of select="$space"/>
			    <filled>
				<clear namelist="xxxxxDummyField2"/>
			    </filled>
			</field>
		    </xsl:if>

		    

		</xsl:otherwise>
	    </xsl:choose>
	</form>
    </xsl:template>

    

    <xsl:template match="      SimpleTextItem[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ] |      SimpleTitle[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:choose>
	    <xsl:when test="       name(..)='SimpleForm' or       name(..)='SimpleContainer'   ">
		<xsl:variable name="itemDummyVar">
		    <xsl:text>xxxxxLocalVar_</xsl:text><xsl:call-template name="MakeId">
			<xsl:with-param name="type">ItemDummyVar</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<field name="{$itemDummyVar}">
		    <catch event="noinput">
			<assign name="{$itemDummyVar}" expr="''"/>
			<reprompt/>
		    </catch>

		    <xsl:call-template name="ProcessCatchs">
			<xsl:with-param name="formTarget" select="$formTarget"/>
			<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>
		    <xsl:call-template name="ProcessLinkActions">
			<xsl:with-param name="formTarget" select="$formTarget"/>
			<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>

		    <prompt>
			<xsl:if test="@bargein">
			    <xsl:attribute name="bargein">
				<xsl:value-of select="@bargein"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:choose>
			    <xsl:when test="@timeout">
				<xsl:attribute name="timeout">
				    <xsl:value-of select="@timeout"/>
				    <xsl:if test="not(contains(@timeout,'s'))">
					<xsl:text>ms</xsl:text>
				    </xsl:if>
				</xsl:attribute>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:attribute name="timeout">50ms</xsl:attribute>
			    </xsl:otherwise>
			</xsl:choose>

			<xsl:if test="@count">
			    <xsl:attribute name="count">
				<xsl:value-of select="@count"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:choose>
			    <xsl:when test="@audiosrc">
				<audio src="{@audiosrc}"/>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:call-template name="RenderOutput"/>
			    </xsl:otherwise>
			</xsl:choose>
		    </prompt>
		</field>
	    </xsl:when>

	    <xsl:when test="name(..)='SimpleText'">
		<xsl:variable name="itemDummyVar">
		    <xsl:text>xxxxxLocalVar_</xsl:text><xsl:call-template name="MakeId">
			<xsl:with-param name="type">ItemDummyVar</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<field name="{$itemDummyVar}">
		    <catch event="noinput">
			<assign name="{$itemDummyVar}" expr="''"/>
			<reprompt/>
		    </catch>

		    <xsl:call-template name="ProcessCatchs">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>
		    <xsl:call-template name="ProcessLinkActions">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>

		    <prompt>
			<xsl:if test="@bargein">
			    <xsl:attribute name="bargein">
				<xsl:value-of select="@bargein"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:choose>
			    <xsl:when test="@timeout">
				<xsl:attribute name="timeout">
				    <xsl:value-of select="@timeout"/>
				    <xsl:if test="not(contains(@timeout,'s'))">
				        <xsl:text>ms</xsl:text>
				    </xsl:if>
				</xsl:attribute>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:attribute name="timeout">50ms</xsl:attribute>
			    </xsl:otherwise>
			</xsl:choose>

			<xsl:if test="@count">
			    <xsl:attribute name="count">
				<xsl:value-of select="@count"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:choose>
			    <xsl:when test="@audiosrc">
				<audio src="{@audiosrc}"/>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:call-template name="RenderOutput"/>
			    </xsl:otherwise>
			</xsl:choose>
		    </prompt>
		</field>
	    </xsl:when>

	    <xsl:when test="name(..)='SimpleCol'">
		<xsl:call-template name="RenderOutput"/>
	    </xsl:when>

	    <xsl:otherwise>
		<prompt>
		    <xsl:if test="@bargein">
			<xsl:attribute name="bargein">
			    <xsl:value-of select="@bargein"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@timeout">
			<xsl:attribute name="timeout">
			    <xsl:value-of select="@timeout"/>
			    <xsl:if test="not(contains(@timeout,'s'))">
				<xsl:text>ms</xsl:text>
			    </xsl:if>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@count">
			<xsl:attribute name="count">
			    <xsl:value-of select="@count"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:choose>
			<xsl:when test="@audiosrc">
			    <audio src="{@audiosrc}"/>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:call-template name="RenderOutput"/>
			</xsl:otherwise>
		    </xsl:choose>
		</prompt>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="GenerateForSayPrompt">
	

	<xsl:choose>
	    <xsl:when test="position()=1"/>
	    <xsl:otherwise>
		<break size="small"/>
		
	    </xsl:otherwise>
	</xsl:choose>

	<xsl:value-of select="$localFor"/>
	<xsl:value-of select="$space"/>
	
	

	






	<xsl:choose>
	    <xsl:when test="name(.)='SimpleBind'">
		<xsl:for-each select="    SimpleDisplay[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/SimpleTextItem[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ">
		    <xsl:call-template name="RenderOutput"/>
		</xsl:for-each>
	    </xsl:when>

	    <xsl:when test="@voiceitem">
		<xsl:value-of select="@voiceitem"/>
	    </xsl:when>

	    <xsl:when test="       SimpleTextItem[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ">
		<xsl:for-each select="    SimpleTextItem[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ">
		    <xsl:call-template name="RenderOutput"/>
		</xsl:for-each>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:apply-templates select="text()"/>
	    </xsl:otherwise>
	</xsl:choose>

	<break size="small"/>
	
	<xsl:value-of select="$localSay"/>
	<xsl:value-of select="$space"/>

	

	<xsl:call-template name="GetKey"/>
    </xsl:template>

    <xsl:template name="GetKey">
	<xsl:choose>
	    <xsl:when test="name(.)='SimpleBind'">
		<xsl:for-each select="    SimpleDisplay[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/SimpleTextItem[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ">
		    <xsl:call-template name="RenderOutput"/>
		</xsl:for-each>
	    </xsl:when>

	    <xsl:when test="@voicekey">
		<xsl:value-of select="translate(@voicekey,'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz')"/>
	    </xsl:when>

	    <xsl:when test="@voiceitem">
		<xsl:value-of select="translate(@voiceitem,'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz')"/>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:apply-templates select="text()" mode="lowerCase"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimpleMenu[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">

	<xsl:variable name="labelCount">
	    <xsl:call-template name="LabelCount"/>
	</xsl:variable>

	<xsl:variable name="id">
	    <xsl:call-template name="MakeId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	

	<xsl:variable name="voiceKeyCount">
	    <xsl:value-of select="       count(    SimpleMenuItem[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        @voicekey    ]       )   "/>
	</xsl:variable>

	<xsl:variable name="itemCount">
	    <xsl:value-of select="       count(    SimpleMenuItem[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ] |    SimpleBind[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/*[     self::SimpleGrammar or     self::SimpleDTMF        ][     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ] and        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/*[     self::SimpleMItem        ][     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    ][        SimpleDisplay[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/SimpleTextItem[     not(modality) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    ]       )   "/>
	</xsl:variable>

	<menu id="{$id}">
	    <xsl:if test="@scope">
		<xsl:attribute name="scope">
		    <xsl:value-of select="@scope"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@dtmf">
		<xsl:attribute name="dtmf">
		    <xsl:value-of select="@dtmf"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:apply-templates select="SimpleProperty"/>

	    

	    <xsl:apply-templates select="SimpleBind" mode="inMenu">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessLinkActionsInMenu">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="       SimpleTextItem |       SimpleTitle   " mode="hrefInMenu">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    

	    <xsl:apply-templates select="../SimpleBind" mode="inMenu">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessParentLinksAndCatchsInMenu">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <catch event="help">
		<prompt>
		    <xsl:value-of select="$localHelp"/>
		    <xsl:if test="$itemCount!=0">
			<xsl:value-of select="'  '"/>
			<xsl:value-of select="$localChoose"/>
			<xsl:value-of select="$space"/>
		    </xsl:if>
		    
		    <xsl:call-template name="GenerateAutoPrompt">
			<xsl:with-param name="labelCount" select="$labelCount"/>
			<xsl:with-param name="voiceKeyCount" select="$voiceKeyCount"/>
			<xsl:with-param name="itemCount" select="$itemCount"/>
		    </xsl:call-template>
		</prompt>
	    </catch>

	    

	    <xsl:choose>
		<xsl:when test="@voicetitle and @voicetitle=''"/>

		<xsl:when test="@voicetitle">
		    <prompt>
			<xsl:value-of select="@voicetitle"/>
			
		    </prompt>
		</xsl:when>

		<xsl:when test="@title">
		    <prompt>
			<xsl:value-of select="@title"/>
			
		    </prompt>
		</xsl:when>
	    </xsl:choose>

	    

	    <xsl:apply-templates select="       SimpleTextItem |       SimpleImage |       SimpleTitle   ">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:if test="       (@autoprompt and not(@autoprompt='false')) or       (not(@autoprompt) and @genprompt and not(@genprompt='false')) or       (not(@autoprompt) and not(@genprompt))   ">
		<prompt>
		    
		    <xsl:if test="$itemCount!=0">
			<xsl:value-of select="$space"/>
			<xsl:value-of select="$localOptions"/>
			<xsl:value-of select="$space"/>
		    </xsl:if>
		    <xsl:call-template name="GenerateAutoPrompt">
			<xsl:with-param name="labelCount" select="$labelCount"/>
			<xsl:with-param name="voiceKeyCount" select="$voiceKeyCount"/>
			<xsl:with-param name="itemCount" select="$itemCount"/>
		    </xsl:call-template>
		</prompt>
	    </xsl:if>

	    <xsl:apply-templates select="SimpleMenuItem">
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>
	</menu>
    </xsl:template>

    

    <xsl:template match="      SimpleMenuItem[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:variable name="itemEvent">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">MenuItemEvent</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <choice event="{$itemEvent}">
		<xsl:if test="@dtmf">
		    <xsl:attribute name="dtmf">
			<xsl:value-of select="@dtmf"/>
		    </xsl:attribute>
		</xsl:if>

		<xsl:apply-templates select="SimpleGrammar">
		    <xsl:with-param name="name" select="''"/>
		    <xsl:with-param name="context" select="'choice'"/>
		</xsl:apply-templates>

		<xsl:call-template name="GetKey"/>
	    </choice>

	    <catch event="{$itemEvent}">
		<xsl:call-template name="Transition">
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		</xsl:call-template>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="SimpleForm[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="containerPos"/>

	<xsl:variable name="formLocalInputs">
	    <xsl:for-each select="       ./*[    self::SimpleFormItem or    self::SimpleFormSelect       ][    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ][    not(@type) or    @type!='file'       ]   ">
		<xsl:value-of select="concat(@name,$space)"/>
	    </xsl:for-each>
	</xsl:variable>

	<xsl:variable name="formTarget">
	    <xsl:value-of select="@target"/>
	</xsl:variable>

	<xsl:variable name="labelCount">
	    <xsl:call-template name="LabelCount"/>
	</xsl:variable>

	<xsl:variable name="target">
	    <xsl:call-template name="Target">
		<xsl:with-param name="formTarget" select="$formTarget"/>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:variable name="id">
	    <xsl:call-template name="MakeId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:variable name="next">
	    <xsl:call-template name="NextDialogId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<form id="{$id}">
	    <xsl:if test="@scope">
		<xsl:attribute name="scope">
		    <xsl:value-of select="@scope"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:apply-templates select="SimpleProperty"/>
	    <xsl:apply-templates select="SimpleGrammar">
		<xsl:with-param name="name" select="''"/>
		<xsl:with-param name="context" select="'form'"/>
	    </xsl:apply-templates>
	    <xsl:apply-templates select="SimpleDTMF">
		<xsl:with-param name="name" select="''"/>
		<xsl:with-param name="context" select="'form'"/>
	    </xsl:apply-templates>

	    

	    <xsl:apply-templates select="SimpleBind">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessLinkActions">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="       SimpleTextItem |       SimpleTitle   " mode="handler">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    

	    <xsl:apply-templates select="../SimpleBind">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessParentLinksAndCatchs">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    

	    <xsl:if test="$labelCount!=0">
		<catch event="help">
		    <prompt>
		        <xsl:value-of select="$space"/>
		        <xsl:value-of select="$localMaySay"/>
		        <xsl:value-of select="$space"/>
		        <xsl:call-template name="GenerateActionLabels">
			    <xsl:with-param name="okCount" select="0"/>
		        </xsl:call-template>
		        <break size="small"/>
		        
		    </prompt>
		    <reprompt/>
		</catch>
	    </xsl:if>

	    

	    <xsl:variable name="titleDummyVar">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">TitleDummyVar</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <xsl:choose>
		<xsl:when test="@voicetitle and @voicetitle=''"/>

		<xsl:when test="@voicetitle">
		    <field name="{$titleDummyVar}">
			<catch event="noinput">
			    <assign name="{$titleDummyVar}" expr="''"/>
			    <reprompt/>
			</catch>

			<prompt timeout="50ms">
			    <xsl:value-of select="@voicetitle"/>
			    
			</prompt>
		    </field>
		</xsl:when>

		<xsl:when test="@title">
		    <field name="{$titleDummyVar}">
			<catch event="noinput">
			    <assign name="{$titleDummyVar}" expr="''"/>
			    <reprompt/>
			</catch>

			<prompt timeout="50ms">
			    <xsl:value-of select="@title"/>
			    
			</prompt>
		    </field>
		</xsl:when>
	    </xsl:choose>

	    

	    <xsl:apply-templates select="       SimpleImage |       SimpleTextItem |       SimpleFormItem |       SimpleFormSelect |       SimpleTitle   ">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:call-template name="AddTimer">
		<xsl:with-param name="containerPos" select="$containerPos"/>
	    </xsl:call-template>

	    

	    <xsl:if test="       *[    (        (     name(.)='Action' or     name(.)='SimpleAction'        ) and        (     @type='continue' or     @type='accept' or     @type='ACCEPT'        )    ) or    (        name(.)='SimpleBind' and        SimpleMatch[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or     contains(@modality,'audio')        ]/SimpleFinish[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or     contains(@modality,'audio')        ]    )       ]   ">
		<block>
		    <xsl:apply-templates select="        *[     (         (      name(.)='Action' or      name(.)='SimpleAction'         ) and         (      @type='continue' or      @type='accept' or      @type='ACCEPT'         )     ) or     (         name(.)='SimpleBind' and         SimpleMatch[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or      contains(@modality,'audio')         ]/SimpleFinish[      not(@modality or @deviceclass) or      contains(@deviceclass,'voice') or contains(@modality,'voice') or      contains(@modality,'audio')         ]     )        ]    " mode="lastActions">
			<xsl:with-param name="formTarget" select="$formTarget"/>
			<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:apply-templates>
		</block>
	    </xsl:if>

	    <xsl:choose>
		<xsl:when test="    $target!='' and    not(starts-with($target,'#'))       ">

		    

		    <block>
			<xsl:variable name="namelist">
			    <xsl:choose>
				<xsl:when test="@submit">
				    <xsl:value-of select="@submit"/>
				</xsl:when>

				<xsl:otherwise>
				    

				    <xsl:value-of select="$formLocalInputs"/>
				</xsl:otherwise>
			    </xsl:choose>
			</xsl:variable>

			<xsl:choose>
			    <xsl:when test="$namelist=''">
				<goto next="{$target}">
				    <xsl:if test="@fetchaudio">
					<xsl:attribute name="fetchaudio">
					    <xsl:value-of select="@fetchaudio"/>
					</xsl:attribute>
				    </xsl:if>
				</goto>
			    </xsl:when>

			    <xsl:otherwise>
				<submit next="{$target}">
				    <xsl:call-template name="AddEncType"/>

				    <xsl:if test="@fetchaudio">
					<xsl:attribute name="fetchaudio">
					    <xsl:value-of select="@fetchaudio"/>
					</xsl:attribute>
				    </xsl:if>

				    <xsl:if test="@method">
					<xsl:attribute name="method">
					    <xsl:value-of select="@method"/>
					</xsl:attribute>
				    </xsl:if>

				    <xsl:attribute name="namelist">
					<xsl:value-of select="$namelist"/>
				    </xsl:attribute>
				</submit>
			    </xsl:otherwise>
			</xsl:choose>
		    </block>
		</xsl:when>

		<xsl:when test="$target!=''">

		    

		    <block>
			<goto next="{$target}">
			    <xsl:if test="@fetchaudio">
				<xsl:attribute name="fetchaudio">
				    <xsl:value-of select="@fetchaudio"/>
				</xsl:attribute>
			    </xsl:if>
			</goto>
		    </block>
		</xsl:when>

		<xsl:when test="not(position()=last())">

		    

		    <block>
			<goto next="#{$next}"/>
		    </block>
		</xsl:when>

		

	    </xsl:choose>
	</form>
    </xsl:template>

    <xsl:template name="AddNonMandatory">
	

	<xsl:if test="   not(@mandatory) or   @mandatory='no'      ">
	    <xsl:variable name="skipCmd">
		<xsl:choose>
		    <xsl:when test="        SimpleProperty[     not(@deviceclass) or     contains(@deviceclass,'voice')        ][     @name='skip-nonmandatory-cmd' and     @value        ]    ">
			<xsl:value-of select="     SimpleProperty[         not(@deviceclass) or         contains(@deviceclass,'voice')     ][         @name='skip-nonmandatory-cmd' and         @value     ]/@value        "/>
		    </xsl:when>

		    <xsl:otherwise>
			<xsl:value-of select="$localSkip"/>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:variable>

	    <link event="xxxxxIgnoreNonmandatoryItem">
		<xsl:call-template name="MakeGrammar">
		    <xsl:with-param name="text" select="$skipCmd"/>
		    <xsl:with-param name="context" select="'link'"/>
		    <xsl:with-param name="id" select="'SkipCmd'"/>
		</xsl:call-template>
	    </link>

	    <catch event="xxxxxIgnoreNonmandatoryItem">
		<assign name="xxxxxLocalVar_{@name}" expr="''"/>
		<assign name="{@name}" expr="''"/>
		<reprompt/>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template name="PathProcessing"/>

    

    <xsl:template name="ProcessValue">
	<xsl:choose>
            <xsl:when test="@value">
	        <xsl:attribute name="expr">
	            <xsl:value-of select="@name"/>
		    <xsl:text>='</xsl:text>
		    <xsl:value-of select="@value"/>
		    <xsl:text>'</xsl:text>
	        </xsl:attribute>
	    </xsl:when>

            <xsl:when test="@default">
	        <xsl:attribute name="expr">
	            <xsl:value-of select="@name"/>
		    <xsl:text>='</xsl:text>
		    <xsl:value-of select="@default"/>
		    <xsl:text>'</xsl:text>
	        </xsl:attribute>
	    </xsl:when>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template name="ProcessHidden">
        <xsl:if test="          @displaymode='hidden' or   (       local-name(.)='SimpleFormItem' and       @type='hidden'   )      ">
	    <xsl:attribute name="cond">false</xsl:attribute>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="SimpleFormItem[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:variable name="type">
	    <xsl:choose>
		<xsl:when test="    @voicetype and    (        (@voicetype='none') or        (@voicetype='boolean') or        (@voicetype='date') or        (@voicetype='digits') or        (@voicetype='currency') or        (@voicetype='number') or        (@voicetype='phone') or        (@voicetype='time') or        (@voicetype='hidden') or        (@voicetype='audio') or        (@voicetype='transfer') or        (@voicetype='literal')    )       ">
		    <xsl:value-of select="@voicetype"/>
		</xsl:when>

		<xsl:when test="    @type and    (        (@type='none') or        (@type='boolean') or        (@type='date') or        (@type='digits') or        (@type='currency') or        (@type='number') or        (@type='phone') or        (@type='time') or        (@type='hidden') or        (@type='audio') or        (@type='transfer') or        (@type='literal') or        (@type='file')    )       ">
		    <xsl:value-of select="@type"/>
		</xsl:when>

		<xsl:when test="           SimpleGrammar or    SimpleDTMF or    @displaymode='hidden' or    @slot       ">none</xsl:when>

		<xsl:otherwise>
		    <xsl:text>literal</xsl:text>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	<xsl:if test="$type!='file'">
	    <xsl:variable name="typeSubdialogURL">
		<xsl:if test="    count(        SimpleProperty[     not(@deviceclass) or     contains(@deviceclass,'voice')        ][     @name='type-subdialog-url' and     @value        ]    )=1       ">
		    <xsl:for-each select="        SimpleProperty[     not(@deviceclass) or     contains(@deviceclass,'voice')        ][     @name='type-subdialog-url' and     @value        ]    ">
			<xsl:value-of select="@value"/>
		    </xsl:for-each>
		</xsl:if>
	    </xsl:variable>

	    <xsl:variable name="typeSubdialogReturnParam">
		<xsl:if test="    count(        SimpleProperty[     not(@deviceclass) or     contains(@deviceclass,'voice')        ][     @name='type-subdialog-return' and     @value        ]    )=1       ">
		    <xsl:for-each select="        SimpleProperty[     not(@deviceclass) or     contains(@deviceclass,'voice')        ][     @name='type-subdialog-return' and     @value        ]    ">
			<xsl:value-of select="@value"/>
		    </xsl:for-each>
		</xsl:if>
	    </xsl:variable>

	    <xsl:choose>
		

		<xsl:when test="           SimpleProperty[        @name='com.oracle.oas.voice.recordvarforpath'    ]       ">
		    <xsl:variable name="inputName" select="@name"/>

		    <xsl:variable name="localInputName">
			<xsl:text>xxxxxLocalVar_</xsl:text>
			<xsl:value-of select="$inputName"/>
		    </xsl:variable>

		    <xsl:variable name="recordVar" select="        SimpleProperty[         @name='com.oracle.oas.voice.recordvarforpath'        ][            position()=last()        ]/@value    "/>

		    <xsl:variable name="defaultPath" select="        SimpleProperty[         @name='com.oracle.oas.voice.defaultrecordpath'        ][            position()=last()        ]/@value    "/>

		    <block>
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>

			<xsl:attribute name="name">
			    <xsl:value-of select="$localInputName"/>
			</xsl:attribute>

			<xsl:copy-of select="            driver:getRecordPathCode(         $driver,         $recordVar,         $defaultPath,         $localInputName     )        "/>

			<xsl:copy-of select="            driver:getRecordPathCode(         $driver,         $recordVar,         $defaultPath,         $inputName     )        "/>
		    </block>
		</xsl:when>


		<xsl:when test="    $typeSubdialogURL!='' and    $typeSubdialogReturnParam!=''       ">
		    <xsl:variable name="subdialogResult">
			<xsl:call-template name="MakeScreech">
			    <xsl:with-param name="type">SubdialogResult</xsl:with-param>
			</xsl:call-template>
		    </xsl:variable>

		    <subdialog name="{$subdialogResult}" src="{$typeSubdialogURL}">
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>

			<xsl:apply-templates select="SimpleProperty"/>
			<xsl:apply-templates select="SimpleCatch">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>
			<xsl:call-template name="RenderFullOutput">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="ItemFilled">
			    <xsl:with-param name="filledType">subdialog</xsl:with-param>
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="subdialogResult" select="$subdialogResult"/>
			    <xsl:with-param name="typeSubdialogReturnParam" select="$typeSubdialogReturnParam"/>
			</xsl:call-template>
		    </subdialog>
		</xsl:when>

		<xsl:when test="$type='literal'">
		    <xsl:variable name="subdialogResult">
			<xsl:call-template name="MakeScreech">
			    <xsl:with-param name="type">SubdialogResult</xsl:with-param>
			</xsl:call-template>
		    </xsl:variable>

		    <xsl:variable name="typeSubdialogReturnParam">chars</xsl:variable>

		    <subdialog name="{$subdialogResult}" src="#xxxxxLiteralSubdialog">
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>

			<xsl:apply-templates select="SimpleProperty"/>
			<xsl:apply-templates select="SimpleCatch">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>
			<xsl:call-template name="RenderFullOutput">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="ItemFilled">
			    <xsl:with-param name="filledType">subdialog</xsl:with-param>
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="subdialogResult" select="$subdialogResult"/>
			    <xsl:with-param name="typeSubdialogReturnParam" select="$typeSubdialogReturnParam"/>
			</xsl:call-template>
		    </subdialog>
		</xsl:when>

		<xsl:when test="$type='transfer'">
		    <transfer>
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>

			<xsl:if test="@bridge">
			    <xsl:attribute name="bridge">
				<xsl:value-of select="@bridge"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@name">
			    <xsl:attribute name="name">
				<xsl:text>xxxxxLocalVar_</xsl:text><xsl:value-of select="@name"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@dest">
			    <xsl:attribute name="dest">
				<xsl:value-of select="driver:destURI($driver,@dest)"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="$VXMLVersion!='1.0'">
			    <xsl:if test="@destexpr">
			        <xsl:attribute name="destexpr">
				    <xsl:value-of select="@destexpr"/>
			        </xsl:attribute>
			    </xsl:if>

			    <xsl:if test="@transferaudio">
			        <xsl:attribute name="transferaudio">
				    <xsl:value-of select="@transferaudio"/>
			        </xsl:attribute>
			    </xsl:if>
			</xsl:if>

			<xsl:if test="@connecttimeout">
			    <xsl:attribute name="connecttimeout">
				<xsl:value-of select="@connecttimeout"/>
				<xsl:if test="not(contains(@connecttimeout,'s'))">
				    <xsl:text>ms</xsl:text>
				</xsl:if>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@maxtime">
			    <xsl:attribute name="maxtime">
				<xsl:value-of select="@maxtime"/>
				<xsl:if test="not(contains(@maxtime,'s'))">
				    <xsl:text>ms</xsl:text>
				</xsl:if>
			    </xsl:attribute>
			</xsl:if>

			<xsl:apply-templates select="SimpleProperty"/>

			<xsl:apply-templates select="SimpleGrammar|SimpleDTMF">
			    <xsl:with-param name="name" select="         concat(      'xxxxxLocalVar_',      @name         )     "/>
			    <xsl:with-param name="context" select="'transfer'"/>
			</xsl:apply-templates>

			<xsl:apply-templates select="SimpleBind">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>

			<xsl:call-template name="ProcessLinkActions">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>
			<xsl:call-template name="ProcessCatchs">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="RenderFullOutput">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="ItemFilled">
			    <xsl:with-param name="filledType">field</xsl:with-param>
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="subdialogResult" select="''"/>
			    <xsl:with-param name="typeSubdialogReturnParam" select="''"/>
			</xsl:call-template>
		    </transfer>
		</xsl:when>

		<xsl:when test="$type='audio'">
		    <record>
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>

			<xsl:if test="@name">
			    <xsl:attribute name="name">
				<xsl:text>xxxxxLocalVar_</xsl:text><xsl:value-of select="@name"/>
			    </xsl:attribute>
			</xsl:if>

			

			<xsl:if test="@beep">
			    <xsl:attribute name="beep">
				<xsl:value-of select="@beep"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@maxtime">
			    <xsl:attribute name="maxtime">
				<xsl:value-of select="@maxtime"/>
				<xsl:if test="not(contains(@maxtime,'s'))">
				    <xsl:text>ms</xsl:text>
				</xsl:if>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@finalsilence">
			    <xsl:attribute name="finalsilence">
				<xsl:value-of select="@finalsilence"/>
				<xsl:if test="not(contains(@finalsilence,'s'))">
				    <xsl:text>ms</xsl:text>
				</xsl:if>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@dtmfterm">
			    <xsl:attribute name="dtmfterm">
				<xsl:value-of select="@dtmfterm"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@modal">
			    <xsl:attribute name="modal">
				<xsl:value-of select="@modal"/>
			    </xsl:attribute>
			</xsl:if>

			

			<xsl:if test="@enctype">
			    <xsl:attribute name="type">
				<xsl:value-of select="@enctype"/>
			    </xsl:attribute>
			</xsl:if>

			

			<xsl:if test="@dest and $VXMLVersion!='1.0'">
			    <xsl:attribute name="dest">
				<xsl:value-of select="@dest"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:call-template name="PathProcessing"/>

			<xsl:apply-templates select="SimpleProperty"/>

			<xsl:apply-templates select="SimpleGrammar|SimpleDTMF">
			    <xsl:with-param name="name" select="         concat(      'xxxxxLocalVar_',      @name         )     "/>
			    <xsl:with-param name="context" select="'record'"/>
			</xsl:apply-templates>

			<xsl:apply-templates select="SimpleBind">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>

			<xsl:call-template name="ProcessLinkActions">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>
			<xsl:call-template name="ProcessCatchs">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="RenderFullOutput">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:call-template name="ItemFilled">
			    <xsl:with-param name="filledType">field</xsl:with-param>
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="subdialogResult" select="''"/>
			    <xsl:with-param name="typeSubdialogReturnParam" select="''"/>
			</xsl:call-template>
		    </record>
		</xsl:when>

		<xsl:otherwise>
		    <field>
			<xsl:call-template name="ProcessValue"/>
			<xsl:call-template name="ProcessHidden"/>


			

			<xsl:if test="@modal">
			    <xsl:attribute name="modal">
				<xsl:value-of select="@modal"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@slot">
			    <xsl:attribute name="slot">
				<xsl:value-of select="@slot"/>
			    </xsl:attribute>
			</xsl:if>

			

			<xsl:if test="     $type!='none' and     $type!='hidden'        ">
			    <xsl:attribute name="type">
				<xsl:value-of select="$type"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@name">
			    <xsl:attribute name="name">
				<xsl:text>xxxxxLocalVar_</xsl:text><xsl:value-of select="@name"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:apply-templates select="SimpleProperty"/>

			<xsl:apply-templates select="     SimpleGrammar |     SimpleDTMF        ">
			    <xsl:with-param name="name" select="         concat(      'xxxxxLocalVar_',      @name         )     "/>
			    <xsl:with-param name="context" select="'field'"/>
			</xsl:apply-templates>

			<xsl:apply-templates select="SimpleBind">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>

			<xsl:call-template name="ProcessLinkActions">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>
			<xsl:call-template name="ProcessCatchs">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			</xsl:call-template>

			<xsl:choose>
			    <xsl:when test="@voiceprompt">
				<xsl:value-of select="@voiceprompt"/>
			    </xsl:when>

			    <xsl:otherwise>
				<xsl:call-template name="RenderFullOutput">
				    <xsl:with-param name="formTarget" select="$formTarget"/>
				    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
				    <xsl:with-param name="id" select="$id"/>
				</xsl:call-template>
			    </xsl:otherwise>
			</xsl:choose>

			<xsl:call-template name="AddNonMandatory"/>

			<xsl:call-template name="ItemFilled">
			    <xsl:with-param name="filledType">field</xsl:with-param>
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="subdialogResult" select="''"/>
			    <xsl:with-param name="typeSubdialogReturnParam" select="''"/>
			</xsl:call-template>
		    </field>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleFormSelect[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or   contains(@modality,'voice') or   contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:variable name="type">none</xsl:variable>

	<xsl:variable name="voiceKeyCount">
	    <xsl:value-of select="       count(    SimpleFormOption[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        @voicekey    ]       )   "/>
	</xsl:variable>

	<xsl:variable name="labelCount">
	    <xsl:call-template name="LabelCount"/>
	</xsl:variable>

	<field>
	    <xsl:call-template name="ProcessHidden"/>

	    <xsl:if test="@name">
		<xsl:attribute name="name">
		    <xsl:text>xxxxxLocalVar_</xsl:text><xsl:value-of select="@name"/>
		</xsl:attribute>
	    </xsl:if>

	    

	    <xsl:if test="@modal">
		<xsl:attribute name="modal">
		    <xsl:value-of select="@modal"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@slot">
		<xsl:attribute name="slot">
		    <xsl:value-of select="@slot"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:apply-templates select="SimpleGrammar | SimpleDTMF">
		<xsl:with-param name="name" select="    concat(        'xxxxxLocalVar_',        @name    )       "/>
		<xsl:with-param name="context" select="'field'"/>
	    </xsl:apply-templates>

	    <xsl:apply-templates select="SimpleBind">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessLinkActions">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    

	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:variable name="itemCount">
		<xsl:value-of select="    count(        SimpleFormOption[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ] |        SimpleOptGroup[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]/SimpleFormOption[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    )       "/>
	    </xsl:variable>

	    <catch event="help">
		<prompt>
		    <xsl:value-of select="$localHelp"/>
		    <xsl:if test="$itemCount!=0">
			<xsl:value-of select="'  '"/>
			<xsl:value-of select="$localChoose"/>
			<xsl:value-of select="$space"/>
		    </xsl:if>
		    
		    <xsl:call-template name="GenerateAutoPrompt">
			<xsl:with-param name="labelCount" select="$labelCount"/>
			<xsl:with-param name="voiceKeyCount" select="$voiceKeyCount"/>
			<xsl:with-param name="itemCount" select="$itemCount"/>
		    </xsl:call-template>
		</prompt>
	    </catch>

	    <xsl:choose>
		<xsl:when test="@voicetitle and @voicetitle=''"/>

		<xsl:when test="@voicetitle">
		    <prompt>
			<xsl:value-of select="@voicetitle"/>
		    </prompt>
		</xsl:when>

		<xsl:when test="@title and @title!=''">
		    <prompt>
			<xsl:value-of select="@title"/>
		    </prompt>
		</xsl:when>
	    </xsl:choose>

	    

	    <xsl:apply-templates select="    SimpleTextItem |    SimpleTitle   ">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    

	    <xsl:if test="       (@autoprompt and not(@autoprompt='false')) or       (not(@autoprompt) and @genprompt and not(@genprompt='false')) or       (not(@autoprompt) and not(@genprompt))   ">
		<prompt>
		    
		    <xsl:value-of select="$space"/>
		    <xsl:if test="$itemCount!=0">
			<xsl:value-of select="$localSelectOne"/>
			<xsl:value-of select="$space"/>
		    </xsl:if>
		    <xsl:call-template name="GenerateAutoPrompt">
			<xsl:with-param name="labelCount" select="$labelCount"/>
			<xsl:with-param name="voiceKeyCount" select="$voiceKeyCount"/>
			<xsl:with-param name="itemCount" select="$itemCount"/>
		    </xsl:call-template>
		    
		</prompt>
	    </xsl:if>

	    

	    <xsl:apply-templates select="       SimpleFormOption |       SimpleOptGroup[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]/SimpleFormOption   "/>

	    <xsl:call-template name="ItemFilled">
		<xsl:with-param name="filledType">field</xsl:with-param>
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
		<xsl:with-param name="subdialogResult" select="''"/>
		<xsl:with-param name="typeSubdialogReturnParam" select="''"/>
	    </xsl:call-template>
	</field>
    </xsl:template>

    

    <xsl:template match="      SimpleFormOption[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<option>
	    <xsl:if test="@value">
		<xsl:attribute name="value">
		    <xsl:value-of select="@value"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@dtmf">
		<xsl:attribute name="dtmf">
		    <xsl:value-of select="@dtmf"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:call-template name="GetKey"/>
	</option>
    </xsl:template>

    

    <xsl:template match="      *[   self::SimpleAction or   self::Action      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type and   not(       @type='help' or       @type='HELP' or       @type='nospeech' or       @type='NOSPEECH' or       @type='noinput' or       @type='NOINPUT' or       @type='nomatch' or       @type='NOMATCH' or       @type='anyerror' or       @type='ANYERROR' or       @type='error' or       @type='ERROR' or       @type='cancel' or       @type='CANCEL' or       @type='badnext' or       @type='BADNEXT' or       @type='prev' or       @type='PREV' or       @type='exit' or       @type='EXIT'   )      ][   @dtmf or   @label or   @voicelabel or   ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or   ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:variable name="triggeringPhrase">
		<xsl:choose>
		    <xsl:when test="@voicelabel">
			<xsl:value-of select="@voicelabel"/>
		    </xsl:when>

		    <xsl:when test="@label">
			<xsl:value-of select="@label"/>
		    </xsl:when>
		</xsl:choose>
	    </xsl:variable>

	    <xsl:variable name="event">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">Event</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <link event="{$event}">
		<xsl:if test="@dtmf">
		    



			    <xsl:call-template name="TextToGrammar">
			        <xsl:with-param name="text" select="@dtmf"/>
			        <xsl:with-param name="context" select="'link'"/>
			        <xsl:with-param name="mode" select="'dtmf'"/>
			        <xsl:with-param name="uid" select="concat('xxxxxDTMFAttr',generate-id(.))"/>
			    </xsl:call-template>
			









		</xsl:if>

		<xsl:if test="@label or @voicelabel">
		    <xsl:call-template name="MakeGrammar">
			<xsl:with-param name="text" select="$triggeringPhrase"/>
			<xsl:with-param name="context" select="'link'"/>
			<xsl:with-param name="id" select="'Action'"/>
		    </xsl:call-template>
		</xsl:if>

		<xsl:apply-templates select="SimpleGrammar | SimpleDTMF">
		    <xsl:with-param name="name" select="''"/>
		    <xsl:with-param name="context" select="'link'"/>
		</xsl:apply-templates>
	    </link>

	    <catch event="{$event}">
		<xsl:call-template name="RenderFullOutput">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>
		<xsl:call-template name="Transition">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		</xsl:call-template>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      *[   self::SimpleAction or   self::Action      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type and   not(       @type='help' or       @type='HELP' or       @type='nospeech' or       @type='NOSPEECH' or       @type='noinput' or       @type='NOINPUT' or       @type='nomatch' or       @type='NOMATCH' or       @type='anyerror' or       @type='ANYERROR' or       @type='error' or       @type='ERROR' or       @type='cancel' or       @type='CANCEL' or       @type='badnext' or       @type='BADNEXT' or       @type='prev' or       @type='PREV' or       @type='exit' or       @type='EXIT'   )      ][   @dtmf or   @label or   @voicelabel or   ./SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] or   ./SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]      ]  " mode="inMenu">
	<xsl:param name="formTarget"/>
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:variable name="triggeringPhrase">
		<xsl:choose>
		    <xsl:when test="@voicelabel">
			<xsl:value-of select="@voicelabel"/>
		    </xsl:when>

		    <xsl:when test="@label">
			<xsl:value-of select="@label"/>
		    </xsl:when>
		</xsl:choose>
	    </xsl:variable>

	    <xsl:variable name="event">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">Event</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <choice event="{$event}">
		<xsl:if test="@dtmf">
		    <xsl:attribute name="dtmf">
			<xsl:value-of select="@dtmf"/>
		    </xsl:attribute>
		</xsl:if>

		<xsl:apply-templates select="SimpleGrammar">
		    <xsl:with-param name="name" select="''"/>
		    <xsl:with-param name="context" select="'choice'"/>
		</xsl:apply-templates>

		<xsl:if test="@label or @voicelabel">
		    <xsl:value-of select="translate($triggeringPhrase,'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz')"/>

		</xsl:if>
	    </choice>

	    <catch event="{$event}">
		<xsl:call-template name="RenderFullOutput">
		    <xsl:with-param name="formTarget" select="''"/>
		    <xsl:with-param name="formLocalInputs" select="''"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>
		<xsl:call-template name="Transition">
		    <xsl:with-param name="formTarget" select="''"/>
		    <xsl:with-param name="formLocalInputs" select="''"/>
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		</xsl:call-template>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      *[   self::Action or   self::SimpleAction      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type='help' or   @type='HELP' or   @type='nospeech' or   @type='NOSPEECH' or   @type='noinput' or   @type='NOINPUT' or   @type='nomatch' or   @type='NOMATCH' or   @type='anyerror' or   @type='ANYERROR' or   @type='error' or   @type='ERROR' or   @type='badnext' or   @type='BADNEXT' or   @type='prev' or   @type='PREV' or   @type='cancel' or   @type='CANCEL'      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:call-template name="ProcessCatchActions">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>
	</xsl:if>
    </xsl:template>

    <xsl:template name="ProcessCatchActions">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:variable name="event">
	    <xsl:choose>
		<xsl:when test="    @type='help' or    @type='HELP'       ">
		    <xsl:text>help</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='nospeech' or    @type='NOSPEECH' or    @type='noinput' or    @type='NOINPUT'       ">
		    <xsl:text>noinput</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='nomatch' or    @type='NOMATCH'       ">
		    <xsl:text>nomatch</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR'       ">
		    <xsl:text>error</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='badnext' or    @type='BADNEXT'       ">
		    <xsl:text>error.badfetch</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='prev' or    @type='PREV' or    @type='cancel' or    @type='CANCEL'       ">
		    <xsl:text>cancel</xsl:text>
		</xsl:when>
	    </xsl:choose>
	</xsl:variable>

	<catch event="{$event}">
	    <xsl:call-template name="GetCount"/>

	    <xsl:call-template name="CatchContents">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>
	    <xsl:call-template name="Transition">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
		<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
	    </xsl:call-template>
	    <xsl:call-template name="Reprompt"/>
	</catch>
    </xsl:template>

    

    <xsl:template match="      *[   self::Action or   self::SimpleAction      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type='help' or   @type='HELP' or   @type='nospeech' or   @type='NOSPEECH' or   @type='noinput' or   @type='NOINPUT' or   @type='nomatch' or   @type='NOMATCH' or   @type='anyerror' or   @type='ANYERROR' or   @type='error' or   @type='ERROR' or   @type='badnext' or   @type='BADNEXT' or   @type='prev' or   @type='PREV' or   @type='cancel' or   @type='CANCEL'      ]  " mode="inMenu">
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:call-template name="ProcessCatchActions">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      *[   self::Action or   self::SimpleAction      ][   not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type='exit' or   @type='EXIT'      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <catch event="exit">
		<xsl:call-template name="GetCount"/>

		<xsl:call-template name="CatchContents">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>
		<xsl:call-template name="Transition">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		</xsl:call-template>

		

		<exit/>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      *[   self::Action or   self::SimpleAction      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type='continue' or   @type='accept' or   @type='ACCEPT'      ]  " mode="lastTextActions">
	<xsl:param name="id"/>

	<xsl:choose>
	    <xsl:when test="       @mimetype and       not(contains($acceptedMIMETypes,concat($space,@mimetype,$space)))   "/>

	    <xsl:otherwise>
		<block>
		    <xsl:call-template name="RenderFullOutput">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>
		    <xsl:call-template name="Transition">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
			<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		    </xsl:call-template>
		</block>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="      *[   self::Action or   self::SimpleAction      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ][   @type='continue' or   @type='accept' or   @type='ACCEPT'      ]  " mode="lastActions">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:choose>
	    <xsl:when test="       @mimetype and       not(contains($acceptedMIMETypes,concat($space,@mimetype,$space)))   "/>

	    <xsl:otherwise>
		<xsl:call-template name="RenderFullOutput">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:call-template>
		<xsl:call-template name="Transition">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		</xsl:call-template>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="      SimpleCatch[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:variable name="event">
	    <xsl:choose>
		<xsl:when test="    @type='help' or    @type='HELP'       ">
		    <xsl:text>help</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='nospeech' or    @type='NOSPEECH' or    @type='noinput' or    @type='NOINPUT'       ">
		    <xsl:text>noinput</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='nomatch' or    @type='NOMATCH'       ">
		    <xsl:text>nomatch</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='anyerror' or    @type='ANYERROR' or    @type='error' or    @type='ERROR'       ">
		    <xsl:text>error</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='badnext' or    @type='BADNEXT'       ">
		    <xsl:text>error.badfetch</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='prev' or    @type='PREV' or    @type='cancel' or    @type='CANCEL'       ">
		    <xsl:text>cancel</xsl:text>
		</xsl:when>

		<xsl:when test="    @type='exit' or    @type='EXIT'       ">
		    <xsl:text>exit</xsl:text>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:value-of select="@type"/>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	<catch event="{$event}">
	    <xsl:call-template name="GetCount"/>

	    <xsl:call-template name="CatchContents">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>
	    <xsl:call-template name="Transition">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
		<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
	    </xsl:call-template>
	    <xsl:call-template name="Reprompt"/>
	</catch>
    </xsl:template>

    

    <xsl:template match="SimpleHelp[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<catch event="help">
	    <xsl:call-template name="GetCount"/>

	    <xsl:call-template name="CatchContents">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>
	    <xsl:call-template name="Transition">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
		<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
	    </xsl:call-template>
	    <xsl:call-template name="Reprompt"/>
	</catch>
    </xsl:template>

    

    <xsl:template match="dollar|Dollar|DOLLAR">
	<xsl:text>$</xsl:text>
    </xsl:template>

    

    <xsl:template match="SimpleImage[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="containerPos"/>

	<xsl:variable name="contentsCount">
	    <xsl:choose>
		<xsl:when test="@alt">
		    <xsl:value-of select="count(* | text())+1"/>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:value-of select="count(* | text())"/>
		</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	<xsl:choose>
	    <xsl:when test="name(..)='SimpleContainer'">
		<xsl:variable name="id">
		    <xsl:call-template name="MakeId">
			<xsl:with-param name="type">Dialog</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<xsl:variable name="next">
		    <xsl:call-template name="NextDialogId">
			<xsl:with-param name="type">Dialog</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<form id="{$id}">
		    <xsl:call-template name="ProcessLinkActions">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>
		    <xsl:call-template name="ProcessCatchs">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>
		    <xsl:call-template name="ProcessParentLinksAndCatchs">
			<xsl:with-param name="formTarget" select="''"/>
			<xsl:with-param name="formLocalInputs" select="''"/>
			<xsl:with-param name="id" select="$id"/>
		    </xsl:call-template>

		    <xsl:variable name="imageDummyVar">
			<xsl:call-template name="MakeScreech">
			    <xsl:with-param name="type">ImageDummyVar</xsl:with-param>
			</xsl:call-template>
		    </xsl:variable>

		    <xsl:if test="$contentsCount!=0">
			<field name="{$imageDummyVar}">
			    <catch event="noinput">
				<assign name="{$imageDummyVar}" expr="''"/>
				<reprompt/>

				<xsl:if test="not(position()=last())">
				    <goto next="#{$next}"/>
				</xsl:if>
			    </catch>

			    <prompt timeout="50ms">
				<xsl:if test="@alt">
				    <xsl:value-of select="@alt"/>
				</xsl:if>
				<xsl:call-template name="RenderOutput"/>
			    </prompt>
			</field>
		    </xsl:if>

		    <xsl:call-template name="AddTimer">
			<xsl:with-param name="containerPos" select="$containerPos"/>
		    </xsl:call-template>

		    <xsl:if test="not(position()=last())">

			

			<block>
			    <goto next="#{$next}"/>
			</block>
		    </xsl:if>
		</form>
	    </xsl:when>

	    <xsl:when test="name(..)='SimpleText'">
		<xsl:variable name="imageDummyVar">
		    <xsl:call-template name="MakeId">
			<xsl:with-param name="type">ImageDummyVar</xsl:with-param>
		    </xsl:call-template>
		</xsl:variable>

		<xsl:if test="$contentsCount!=0">
		    <field name="{$imageDummyVar}">
			<catch event="noinput">
			    <assign name="{$imageDummyVar}" expr="''"/>
			    <reprompt/>
			</catch>

			<prompt timeout="50ms">
			    <xsl:if test="@alt">
				<xsl:value-of select="@alt"/>
			    </xsl:if>

			    <xsl:call-template name="RenderOutput"/>
			</prompt>
		    </field>
		</xsl:if>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:if test="$contentsCount!=0">
		    <prompt>
			<xsl:if test="@alt">
			    <xsl:value-of select="@alt"/>
			</xsl:if>

			<xsl:call-template name="RenderOutput"/>
		    </prompt>
		</xsl:if>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="value[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')][@expr]">
	<xsl:choose>
	    <xsl:when test="       $VXMLVersion='1.0' or       not(@class)   ">
		<value expr="{@expr}">
		    <xsl:if test="@class">
			<xsl:attribute name="class">
			    <xsl:value-of select="@class"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@mode and $VXMLVersion='1.0'">
			<xsl:attribute name="mode">
			    <xsl:value-of select="@mode"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@src and $VXMLVersion='1.0'">
			<xsl:attribute name="recsrc">
			    <xsl:value-of select="@src"/>
			</xsl:attribute>
		    </xsl:if>
		</value>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:variable name="effectiveClass">
                    <xsl:call-template name="CoercedSayAsClass">
                        <xsl:with-param name="class" select="@class"/>
                        <xsl:with-param name="version" select="$VXMLVersion"/>
                    </xsl:call-template>
		</xsl:variable>

		<xsl:choose>
		    <xsl:when test="$effectiveClass!=''">
		        <xsl:element name="{$sayasElement}">
		            <xsl:attribute name="{$sayasType}">
			        <xsl:value-of select="$effectiveClass"/>
		            </xsl:attribute>

		            <value expr="{@expr}"/>
		        </xsl:element>
		    </xsl:when>

		    <xsl:otherwise>
		        <value expr="{@expr}"/>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimpleValue[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:choose>
	    <xsl:when test="       $VXMLVersion='1.0' or       not(@class)   ">
		<value>
		    <xsl:attribute name="expr">
			<xsl:call-template name="NameAttrToExpr"/>
		    </xsl:attribute>

		    <xsl:if test="@class">
			<xsl:attribute name="class">
			    <xsl:value-of select="@class"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@mode and $VXMLVersion='1.0'">
			<xsl:attribute name="mode">
			    <xsl:value-of select="@mode"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@recsrc and $VXMLVersion='1.0'">
			<xsl:attribute name="recsrc">
			    <xsl:value-of select="@recsrc"/>
			</xsl:attribute>
		    </xsl:if>
		</value>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:variable name="effectiveClass">
                    <xsl:call-template name="CoercedSayAsClass">
                        <xsl:with-param name="class" select="@class"/>
                        <xsl:with-param name="version" select="$VXMLVersion"/>
                    </xsl:call-template>
		</xsl:variable>

		<xsl:choose>
		    <xsl:when test="$effectiveClass!=''">
		        <xsl:element name="{$sayasElement}">
		            <xsl:attribute name="{$sayasType}">
			        <xsl:value-of select="$effectiveClass"/>
		            </xsl:attribute>

		            <value>
			        <xsl:attribute name="expr">
				    <xsl:call-template name="NameAttrToExpr"/>
			        </xsl:attribute>
		            </value>
		        </xsl:element>
		    </xsl:when>

		    <xsl:otherwise>
                        <value>
                            <xsl:attribute name="expr">
				<xsl:call-template name="NameAttrToExpr"/>
                            </xsl:attribute>
                        </value>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template match="SimpleValue[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]" mode="CSIML">
	<xsl:choose>
	    <xsl:when test="       $VXMLVersion='1.0' or       not(@class)   ">
		<xsl:text disable-output-escaping="yes">&lt;value</xsl:text>
		    <xsl:text> expr="</xsl:text>
			<xsl:call-template name="NameAttrToExpr"/>
		    <xsl:text>"</xsl:text>

		    <xsl:if test="@class">
			<xsl:text> class="</xsl:text>
                            <xsl:call-template name="CoercedSayAsClass">
                                <xsl:with-param name="class" select="@class"/>
                                <xsl:with-param name="version" select="$VXMLVersion"/>
                            </xsl:call-template>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@mode and $VXMLVersion='1.0'">
			<xsl:text> mode="</xsl:text>
			    <xsl:value-of select="@mode"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@recsrc and $VXMLVersion='1.0'">
			<xsl:text> recsrc="</xsl:text>
			    <xsl:value-of select="@recsrc"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>
		<xsl:text>/></xsl:text>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:variable name="effectiveClass">
                    <xsl:call-template name="CoercedSayAsClass">
                        <xsl:with-param name="class" select="@class"/>
                        <xsl:with-param name="version" select="$VXMLVersion"/>
                    </xsl:call-template>
		</xsl:variable>

		<xsl:choose>
		    <xsl:when test="$effectiveClass!=''">
			<xsl:text disable-output-escaping="yes">&lt;</xsl:text>
		        <xsl:value-of select="$sayasElement"/>
		            <xsl:value-of select="concat($space,$sayasType)"/>
			    <xsl:text>="</xsl:text>
			        <xsl:value-of select="$effectiveClass"/>
			    <xsl:text>"</xsl:text>
			<xsl:text>></xsl:text>

			    <xsl:text disable-output-escaping="yes">&lt;value</xsl:text>
				<xsl:text> expr="</xsl:text>
				    <xsl:call-template name="NameAttrToExpr"/>
			        <xsl:text>"</xsl:text>
		            <xsl:text>/></xsl:text>
			<xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
		        <xsl:value-of select="$sayasElement"/>
			<xsl:text>></xsl:text>
		    </xsl:when>

		    <xsl:otherwise>
			<xsl:text disable-output-escaping="yes">&lt;value</xsl:text>
			    <xsl:text> expr="</xsl:text>
				<xsl:call-template name="NameAttrToExpr"/>
			    <xsl:text>"</xsl:text>
                        <xsl:text>></xsl:text>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    

    

    <xsl:template match="      *[   self::audio or   self::SimpleAudio      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:choose>
	    <xsl:when test="@src">
	        <audio src="{@src}">
	            <xsl:call-template name="AddCaching"/>
	            <xsl:call-template name="RenderOutput"/>
	        </audio>
	    </xsl:when>

	    <xsl:when test="@name">
	        <xsl:choose>
		    <xsl:when test="$VXMLVersion='1.0'">
		        <value expr="{@name}"/>
		    </xsl:when>

		    <xsl:otherwise>
		        <audio expr="{@name}"/>
		    </xsl:otherwise>
	        </xsl:choose>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:call-template name="RenderOutput"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template match="      SimpleAudio[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="CSIML">
	<xsl:choose>
	    <xsl:when test="@src">
	        <xsl:text disable-output-escaping="yes">&lt;audio src="</xsl:text>
		<xsl:value-of select="@src"/>
		<xsl:text>"</xsl:text>
		<xsl:call-template name="AddCSIMLCaching"/>
		<xsl:text>></xsl:text>
		    <xsl:apply-templates mode="CSIML"/>
	        <xsl:text disable-output-escaping="yes">&lt;/audio></xsl:text>
	    </xsl:when>

	    <xsl:when test="@name">
	        <xsl:choose>
		    <xsl:when test="$VXMLVersion='1.0'">
		        <xsl:text disable-output-escaping="yes">&lt;value expr="</xsl:text>
			<xsl:value-of select="@name"/>
			<xsl:text>"/></xsl:text>
		    </xsl:when>

		    <xsl:otherwise>
		        <xsl:text disable-output-escaping="yes">&lt;audio expr="</xsl:text>
			<xsl:value-of select="@name"/>
			<xsl:text>"/></xsl:text>
		    </xsl:otherwise>
	        </xsl:choose>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:apply-templates mode="CSIML"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="      *[   self::break or   self::SimpleBreak      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<break>
	    <xsl:choose>
		<xsl:when test="$VXMLVersion='1.0'">
		    <xsl:if test="@msecs">
			<xsl:attribute name="msecs">
			    <xsl:value-of select="@msecs"/>
			</xsl:attribute>
		    </xsl:if>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:if test="@msecs">
			<xsl:attribute name="time">
			    <xsl:value-of select="concat(@msecs,'ms')"/>
			</xsl:attribute>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>

	    <xsl:if test="@size">
		<xsl:attribute name="size">
		    <xsl:value-of select="@size"/>
		</xsl:attribute>
	    </xsl:if>
	</break>
    </xsl:template>

    <xsl:template match="      SimpleBreak[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="CSIML">
	<xsl:text disable-output-escaping="yes">&lt;break</xsl:text>
	    <xsl:choose>
		<xsl:when test="$VXMLVersion='1.0'">
		    <xsl:if test="@msecs">
			<xsl:text> msecs="</xsl:text>
			<xsl:value-of select="@msecs"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:if test="@msecs">
			<xsl:text> time="</xsl:text>
			<xsl:value-of select="concat(@msecs,'ms')"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>

	    <xsl:if test="@size">
		<xsl:text> size="</xsl:text>
		<xsl:value-of select="@size"/>
		<xsl:text>"</xsl:text>
	    </xsl:if>
	<xsl:text>></xsl:text>
    </xsl:template>

    

    <xsl:template match="      *[   self::SimpleEm or   self::emp or   self::em      ][   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:element name="{$empElement}">
	    <xsl:if test="@level">
		<xsl:attribute name="level">
		    <xsl:value-of select="@level"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:call-template name="RenderOutput"/>
	</xsl:element>
    </xsl:template>

    <xsl:template match="      SimpleEm[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="CSIML">
	<xsl:text disable-output-escaping="yes">&lt;</xsl:text>
	<xsl:value-of select="$empElement"/>
	    <xsl:if test="@level">
		<xsl:text> level="</xsl:text>
		<xsl:value-of select="@level"/>
		<xsl:text>"</xsl:text>
	    </xsl:if>
	<xsl:text>></xsl:text>

	    <xsl:apply-templates mode="CSIML"/>

	<xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
	<xsl:value-of select="$empElement"/>
	    <xsl:if test="@level">
		<xsl:text> level="</xsl:text>
		<xsl:value-of select="@level"/>
		<xsl:text>"</xsl:text>
	    </xsl:if>
	<xsl:text>></xsl:text>
    </xsl:template>

    

    <xsl:template name="CoercedSayAsClass">
        <xsl:param name="class"/>
        <xsl:param name="version"/>

	<xsl:choose>
	    <xsl:when test="$version='1.0'">
	        <xsl:choose>
	            <xsl:when test="starts-with($class,'vxml:')">
	                <xsl:value-of select="substring-after($class,'vxml:')"/>
	            </xsl:when>
	            <xsl:when test="               $class='acronym' or               $class='spell-out'           ">literal</xsl:when>
	            <xsl:when test="$class='telephone'">phone</xsl:when>
	            <xsl:when test="$class='number:digits'">digits</xsl:when>
	            <xsl:when test="starts-with($class,'number:')">
	                <xsl:value-of select="substring-after($class,'number:')"/>
	            </xsl:when>
	            <xsl:when test="starts-with($class,'date')">date</xsl:when>
	            <xsl:when test="starts-with($class,'time')">time</xsl:when>
	            <xsl:when test="               $class='measure' or               $class='name' or               $class='address' or               starts-with($class,'duration') or               starts-with($class,'net')           "/>
	            <xsl:otherwise>
	                <xsl:value-of select="$class"/>
	            </xsl:otherwise>
	        </xsl:choose>
	    </xsl:when>

	    <xsl:otherwise>
	        <xsl:choose>
	            <xsl:when test="$class='phone'">telephone</xsl:when>
	            <xsl:when test="$class='digits'">number:digits</xsl:when>
	            <xsl:when test="$class='literal'">spell-out</xsl:when>
	            <xsl:otherwise>
	                <xsl:value-of select="$class"/>
	            </xsl:otherwise>
	        </xsl:choose>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template name="GetInheritedProperty">
        <xsl:param name="name"/>

	<xsl:choose>
	    <xsl:when test="       SimpleProperty[           not(@deviceclass) or contains(@deviceclass,'voice')       ][           @name=$name       ]   ">
	        <xsl:value-of select="           SimpleProperty[               not(@deviceclass) or contains(@deviceclass,'voice')           ][               @name=$name           ][        position()=last()    ]/@value       "/>
	    </xsl:when>

	    <xsl:when test="name(.)='SimpleResult'"/>

	    <xsl:otherwise>
	        <xsl:for-each select="..">
		    <xsl:call-template name="GetInheritedProperty">
		        <xsl:with-param name="name" select="$name"/>
		    </xsl:call-template>
		</xsl:for-each>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimpleSpeech[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
        <xsl:variable name="effectiveClass">
            <xsl:call-template name="CoercedSayAsClass">
                <xsl:with-param name="class" select="@class"/>
                <xsl:with-param name="version" select="$VXMLVersion"/>
            </xsl:call-template>
        </xsl:variable>

	<xsl:choose>
	    <xsl:when test="@lib">
		<xsl:variable name="matchClass">
		    <xsl:for-each select="..">
		        <xsl:call-template name="GetInheritedProperty">
		            <xsl:with-param name="name" select="'catspeech_matchClass'"/>
		        </xsl:call-template>
		    </xsl:for-each>
		</xsl:variable>

		<xsl:variable name="preprocessClass">
		    <xsl:for-each select="..">
		        <xsl:call-template name="GetInheritedProperty">
		            <xsl:with-param name="name" select="'catspeech_preprocessClass'"/>
		        </xsl:call-template>
		    </xsl:for-each>
		</xsl:variable>

		<xsl:variable name="phraseXML">
		    <xsl:text disable-output-escaping="yes">&lt;cs_interface version="1.0">
		    &lt;phrase libraryName="</xsl:text>
		    <xsl:value-of select="@lib"/>

		    
		    <xsl:if test="$matchClass!=''">
		        <xsl:text>" matchClass="</xsl:text>
			<xsl:value-of select="$matchClass"/>
		    </xsl:if>

		    <xsl:if test="$preprocessClass!=''">
		        <xsl:text>" preprocessClass="</xsl:text>
			<xsl:value-of select="$preprocessClass"/>
		    </xsl:if>

		    <xsl:if test="@lang or $languageDefined='true'">
		        <xsl:text>" languageCode="</xsl:text>
		        <xsl:choose>
			    <xsl:when test="@lang">
			        <xsl:value-of select="@lang"/>
			    </xsl:when>

			    <xsl:otherwise>
			        <xsl:value-of select="$language"/>
			    </xsl:otherwise>
		        </xsl:choose>
		    </xsl:if>

		    <xsl:text>">
		    </xsl:text>
			<xsl:apply-templates mode="CSIML"/>
		    <xsl:text disable-output-escaping="yes">
		    &lt;/phrase>
		    &lt;/cs_interface>
		    </xsl:text>
		</xsl:variable>

		<xsl:variable name="catSpeechOutput" select="p2g:getCatSpeech($phraseXML)"/>

		<xsl:choose>
		    <xsl:when test="starts-with($catSpeechOutput,'&lt;cs_interface')">
			<xsl:call-template name="RenderOutput"/>
		    </xsl:when>

		    <xsl:otherwise>
		        <xsl:value-of disable-output-escaping="yes" select="$catSpeechOutput"/>
		    </xsl:otherwise>
		</xsl:choose>
	    </xsl:when>

	    <xsl:when test="       (@rate or @vol or @pitch or @range) and       (@sub or $effectiveClass!='' or @phon)   ">
		<xsl:element name="{$prosElement}">
		    <xsl:if test="@rate">
			<xsl:attribute name="rate">
			    <xsl:value-of select="@rate"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@vol">
			<xsl:attribute name="vol">
			    <xsl:value-of select="@vol"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@pitch">
			<xsl:attribute name="pitch">
			    <xsl:value-of select="@pitch"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@range">
			<xsl:attribute name="range">
			    <xsl:value-of select="@range"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:element name="{$sayasElement}">
			<xsl:if test="@sub">
			    <xsl:attribute name="sub">
				<xsl:value-of select="@sub"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="$effectiveClass!=''">
			    <xsl:attribute name="{$sayasType}">
				<xsl:value-of select="$effectiveClass"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:if test="@phon">
			    <xsl:attribute name="phon">
				<xsl:value-of select="@phon"/>
			    </xsl:attribute>
			</xsl:if>

			<xsl:call-template name="RenderOutput"/>
		    </xsl:element>
		</xsl:element>
	    </xsl:when>

	    <xsl:when test="       (@rate or @vol or @pitch or @range) and       not(@sub or $effectiveClass!='' or @phon)   ">
		<xsl:element name="{$prosElement}">
		    <xsl:if test="@rate">
			<xsl:attribute name="rate">
			    <xsl:value-of select="@rate"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@vol">
			<xsl:attribute name="vol">
			    <xsl:value-of select="@vol"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@pitch">
			<xsl:attribute name="pitch">
			    <xsl:value-of select="@pitch"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@range">
			<xsl:attribute name="range">
			    <xsl:value-of select="@range"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:call-template name="RenderOutput"/>
		</xsl:element>
	    </xsl:when>

	    <xsl:when test="       not(@rate or @vol or @pitch or @range) and       (@sub or $effectiveClass!='' or @phon)   ">
		<xsl:element name="{$sayasElement}">
		    <xsl:if test="@sub">
			<xsl:attribute name="sub">
			    <xsl:value-of select="@sub"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="$effectiveClass!=''">
			<xsl:attribute name="{$sayasType}">
			    <xsl:value-of select="$effectiveClass"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:if test="@phon">
			<xsl:attribute name="phon">
			    <xsl:value-of select="@phon"/>
			</xsl:attribute>
		    </xsl:if>

		    <xsl:call-template name="RenderOutput"/>
		</xsl:element>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:call-template name="RenderOutput"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template match="text()" mode="CSIML">
        <xsl:apply-templates select="." mode="flatten"/>
    </xsl:template>

    <xsl:template match="SimpleSpeech[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]" mode="CSIML">
        <xsl:variable name="effectiveClass">
            <xsl:call-template name="CoercedSayAsClass">
                <xsl:with-param name="class" select="@class"/>
                <xsl:with-param name="version" select="'2.0'"/>
            </xsl:call-template>
        </xsl:variable>

	<xsl:choose>
	    <xsl:when test="@lib">
                <xsl:text disable-output-escaping="yes">&lt;phrase</xsl:text>
                
                <xsl:if test="@lang">
                    <xsl:text> languageCode="</xsl:text>
                        <xsl:value-of select="@lang"/>
                    <xsl:text>"</xsl:text>
                </xsl:if>

                <xsl:text> libraryName="</xsl:text>
                <xsl:value-of select="@lib"/>
                <xsl:text>"</xsl:text>

                <xsl:text>>
                </xsl:text>
                    <xsl:apply-templates mode="CSIML"/>
                <xsl:text disable-output-escaping="yes">
                &lt;/phrase>
                </xsl:text>
	    </xsl:when>

	    <xsl:when test="       (@rate or @vol or @pitch or @range or @inflection) and       (@sub or $effectiveClass!='' or @phon)   ">
		<xsl:text disable-output-escaping="yes">&lt;</xsl:text>
		<xsl:value-of select="$prosElement"/>
		    <xsl:if test="@rate">
			<xsl:text> rate="</xsl:text>
			<xsl:value-of select="@rate"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@vol">
			<xsl:text> vol="</xsl:text>
			<xsl:value-of select="@vol"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@pitch">
			<xsl:text> pitch="</xsl:text>
			<xsl:value-of select="@pitch"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@range">
			<xsl:text> range="</xsl:text>
			<xsl:value-of select="@range"/>
			<xsl:text>:</xsl:text>
		    </xsl:if>

		    <xsl:if test="@inflection">
			<xsl:text> inflection="</xsl:text>
			<xsl:value-of select="@inflection"/>
			<xsl:text>:</xsl:text>
		    </xsl:if>

		    <xsl:text>></xsl:text>

		    <xsl:text disable-output-escaping="yes">&lt;</xsl:text>
		    <xsl:value-of select="$sayasElement"/>
			<xsl:if test="@sub">
			    <xsl:text> sub="</xsl:text>
			    <xsl:value-of select="@sub"/>
			    <xsl:text>"</xsl:text>
			</xsl:if>

			<xsl:if test="$effectiveClass!=''">
			    <xsl:value-of select="concat(' ',$sayasType)"/>
			    <xsl:text>="</xsl:text>
			    <xsl:value-of select="$effectiveClass"/>
			    <xsl:text>"</xsl:text>
			</xsl:if>

			<xsl:if test="@phon">
			    <xsl:text> phon="</xsl:text>
			    <xsl:value-of select="@phon"/>
			    <xsl:text>"</xsl:text>
			</xsl:if>
		    <xsl:text>></xsl:text>
			<xsl:apply-templates mode="CSIML"/>
		    <xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
		    <xsl:value-of select="$sayasElement"/>
		    <xsl:text>></xsl:text>
                <xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
                <xsl:value-of select="$prosElement"/>
                <xsl:text>></xsl:text>
	    </xsl:when>

	    <xsl:when test="       (@rate or @vol or @pitch or @range or @inflection) and       not(@sub or $effectiveClass!='' or @phon)   ">
		<xsl:text disable-output-escaping="yes">&lt;</xsl:text>
		<xsl:value-of select="$prosElement"/>
		    <xsl:if test="@rate">
			<xsl:text> rate="</xsl:text>
			<xsl:value-of select="@rate"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@vol">
			<xsl:text> vol="</xsl:text>
			<xsl:value-of select="@vol"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@pitch">
			<xsl:text> pitch="</xsl:text>
			<xsl:value-of select="@pitch"/>
			<xsl:text>"</xsl:text>
		    </xsl:if>

		    <xsl:if test="@range">
			<xsl:text> range="</xsl:text>
			<xsl:value-of select="@range"/>
			<xsl:text>:</xsl:text>
		    </xsl:if>

		    <xsl:if test="@inflection">
			<xsl:text> inflection="</xsl:text>
			<xsl:value-of select="@inflection"/>
			<xsl:text>:</xsl:text>
		    </xsl:if>

		    <xsl:text>></xsl:text>

		    <xsl:apply-templates mode="CSIML"/>
                <xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
                <xsl:value-of select="$prosElement"/>
                <xsl:text>></xsl:text>
	    </xsl:when>

	    <xsl:when test="       not(@rate or @vol or @pitch or @range or @inflection) and       (@sub or $effectiveClass!='' or @phon)   ">
                <xsl:text disable-output-escaping="yes">&lt;</xsl:text>
                <xsl:value-of select="$sayasElement"/>
                    <xsl:if test="@sub">
                        <xsl:text> sub="</xsl:text>
                        <xsl:value-of select="@sub"/>
                        <xsl:text>"</xsl:text>
                    </xsl:if>

                    <xsl:if test="$effectiveClass!=''">
                        <xsl:value-of select="concat(' ',$sayasType)"/>
                        <xsl:text>="</xsl:text>
                        <xsl:value-of select="$effectiveClass"/>
                        <xsl:text>"</xsl:text>
                    </xsl:if>

                    <xsl:if test="@phon">
                        <xsl:text> phon="</xsl:text>
                        <xsl:value-of select="@phon"/>
                        <xsl:text>"</xsl:text>
                    </xsl:if>
		<xsl:text>></xsl:text>
                    <xsl:apply-templates mode="CSIML"/>
                <xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
                <xsl:value-of select="$sayasElement"/>
                <xsl:text>></xsl:text>
	    </xsl:when>

	    <xsl:otherwise>
                <xsl:apply-templates mode="CSIML"/>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    <xsl:template match="*" mode="CSIML">
        <xsl:apply-templates mode="CSIML"/>
    </xsl:template>

    

    <xsl:template match="pros">
	<xsl:element name="{$prosElement}">
	    <xsl:if test="@rate">
		<xsl:attribute name="rate">
		    <xsl:value-of select="@rate"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@vol">
		<xsl:attribute name="vol">
		    <xsl:value-of select="@vol"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@pitch">
		<xsl:attribute name="pitch">
		    <xsl:value-of select="@pitch"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@range">
		<xsl:attribute name="range">
		    <xsl:value-of select="@range"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:call-template name="RenderOutput"/>
	</xsl:element>
    </xsl:template>

    

    <xsl:template match="sayas">
	<xsl:element name="{$sayasElement}">
	    <xsl:if test="@sub">
		<xsl:attribute name="sub">
		    <xsl:value-of select="@sub"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@class">
		<xsl:attribute name="{$sayasType}">
		    <xsl:value-of select="@class"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@phon">
		<xsl:attribute name="phon">
		    <xsl:value-of select="@phon"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:call-template name="RenderOutput"/>
	</xsl:element>
    </xsl:template>

    

    <xsl:template match="div">
	<div>
	    <xsl:if test="@type">
		<xsl:attribute name="type">
		    <xsl:value-of select="@type"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:call-template name="RenderOutput"/>
	</div>
    </xsl:template>

    <xsl:template name="TranslatedMIMEType">
        <xsl:param name="type"/>
        <xsl:param name="mode"/>

	<xsl:value-of select="driver:TranslatedMIMEType($driver,$mode,$type)"/>
    </xsl:template>

    <xsl:variable name="generatedGrammarType" select="$DriverClass"/>

    

    <xsl:template match="      SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')] |      SimpleDTMF[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]  ">
	<xsl:param name="name"/>
	<xsl:param name="context"/>

	

	<xsl:variable name="mode">
	    <xsl:choose>
		<xsl:when test="name(.)='SimpleGrammar'">voice</xsl:when>
		<xsl:when test="name(.)='SimpleDTMF'">dtmf</xsl:when>
	    </xsl:choose>
	</xsl:variable>

	

	<xsl:variable name="elementName">
	    <xsl:choose>
		<xsl:when test="$VXMLVersion!='1.0'">grammar</xsl:when>
		<xsl:when test="name(.)='SimpleGrammar'">grammar</xsl:when>
		<xsl:when test="name(.)='SimpleDTMF'">dtmf</xsl:when>
	    </xsl:choose>
	</xsl:variable>

	

	<xsl:variable name="contentIsXML">
	    <xsl:choose>
		<xsl:when test="    *[        not(     local-name(.)='grammar' or     name(.)='SimpleCache' or     (         text() and         translate(.,'     ','')=''     )        )    ] or    not(count(*[local-name(.)='grammar'])=1)       ">false</xsl:when>
		<xsl:otherwise>true</xsl:otherwise>
	    </xsl:choose>
	</xsl:variable>

	

        <xsl:variable name="uid">
            <xsl:call-template name="MakeScreech">
                <xsl:with-param name="type" select="$mode"/>
            </xsl:call-template>
        </xsl:variable>

	

	<xsl:variable name="type">
	    <xsl:choose>
		<xsl:when test="@grammartype">
	            <xsl:call-template name="TranslatedMIMEType">
	                <xsl:with-param name="type" select="@grammartype"/>
	                <xsl:with-param name="mode" select="$mode"/>
	            </xsl:call-template>
		</xsl:when>

		<xsl:when test="@type">
	            <xsl:call-template name="TranslatedMIMEType">
	                <xsl:with-param name="type" select="@type"/>
	                <xsl:with-param name="mode" select="$mode"/>
	            </xsl:call-template>
		</xsl:when>

		<xsl:when test="@src and starts-with(@src,'builtin:')"/>

		<xsl:when test="(@grammarsrc or @src) and $generatedGrammarType!=''">
		    <xsl:choose>
		        <xsl:when test="$mode='dtmf'">
			    <xsl:value-of select="$XMLToGrammarDTMFMIMEType"/>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:value-of select="$XMLToGrammarVoiceMIMEType"/>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:when>

		<xsl:when test="@src or @grammarsrc"/>

		<xsl:when test="$contentIsXML='true'">
		    <xsl:choose>
			<xsl:when test="$mode='voice'">
			    <xsl:value-of select="$XMLToGrammarVoiceMIMEType"/>
			</xsl:when>

			<xsl:when test="$mode='dtmf'">
			    <xsl:value-of select="$XMLToGrammarDTMFMIMEType"/>
			</xsl:when>
		    </xsl:choose>
		</xsl:when>

		<xsl:when test="$mode='voice' and $defaultGrammarType!=''">
		    <xsl:value-of select="$defaultGrammarType"/>
		</xsl:when>

		<xsl:when test="$mode='dtmf' and $defaultDTMFType!=''">
		    <xsl:value-of select="$defaultDTMFType"/>
		</xsl:when>
	    </xsl:choose>
	</xsl:variable>

	

	<xsl:variable name="gheaders">
	    <xsl:call-template name="GetInheritedProperty">
		<xsl:with-param name="name" select="'com.oracle.oas.voice.grammarrelayedheaders'"/>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:variable name="src">
	    <xsl:choose>
		<xsl:when test="@src and starts-with(@src,'builtin:')">
		    <xsl:value-of select="@src"/>
		</xsl:when>

		<xsl:when test="@grammarsrc">
		    <xsl:choose>
		        <xsl:when test="            @grammartype or     @type or     $generatedGrammarType=''        ">
		            <xsl:value-of select="@grammarsrc"/>
			</xsl:when>

			<xsl:otherwise>
			    

			    <xsl:value-of select="         p2g:processGrammar(             @grammarsrc,      'xml',      'application/srgs+xml',      $generatedGrammarType,      $type,      $name,      $context,      'xxxxxExtGrm',      '1.0',      $language,      $mode,      '',      'semantics/1.0',      ''         )     "/>
			    <xsl:text>&amp;gheaders=</xsl:text>
			    <xsl:value-of select="translate($gheaders,$space,'+')"/>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:when>

		<xsl:when test="@src">
		    <xsl:choose>
		        <xsl:when test="            @grammartype or     @type or     $generatedGrammarType=''        ">
		            <xsl:value-of select="@src"/>
			</xsl:when>

			<xsl:otherwise>
			    <xsl:value-of select="         p2g:processGrammar(             @src,      'xml',      'appplication/srgs+xml',      $generatedGrammarType,      $type,      $name,      $context,      'xxxxxExtGrm',      '1.0',      $language,      $mode,      '',      'semantics/1.0',      ''         )     "/>
			    <xsl:text>&amp;gheaders=</xsl:text>
			    <xsl:value-of select="translate($gheaders,$space,'+')"/>
			</xsl:otherwise>
		    </xsl:choose>
		</xsl:when>
	    </xsl:choose>
	</xsl:variable>

	<xsl:choose>
	    <xsl:when test="       @grammarsrc or       @src or       @grammartype or       @type or       $contentIsXML='false'   ">
	        <xsl:element name="{$elementName}">
	            <xsl:if test="$VXMLVersion!='1.0'">
		        <xsl:attribute name="mode">
		            <xsl:value-of select="$mode"/>
		        </xsl:attribute>
	            </xsl:if>

	            <xsl:if test="@scope">
		        <xsl:attribute name="scope">
		            <xsl:value-of select="@scope"/>
		        </xsl:attribute>
	            </xsl:if>

	            <xsl:if test="@grammarsrc or @src">
		        <xsl:attribute name="src">
		            <xsl:value-of select="$src"/>
		        </xsl:attribute>
	            </xsl:if>

	            <xsl:if test="$type!=''">
		        <xsl:attribute name="type">
		            <xsl:value-of select="$type"/>
		        </xsl:attribute>
	            </xsl:if>

	            <xsl:call-template name="AddCaching"/>

	            <xsl:choose>
		        

		        <xsl:when test="@grammarsrc or @src"/>

		        <xsl:when test="            @grammartype or            @type or            $contentIsXML='false'               ">
		            <xsl:copy-of select="                text() |                *[name(.) != 'SimpleCache']            "/>
		        </xsl:when>

			



















	            </xsl:choose>
	        </xsl:element>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:for-each select="*[local-name(.)='grammar']">
		    <xsl:copy-of select="        driver:ExtXMLToGrammar(            $driver,     $name,     $context,     $uid,     @scope,     '1.0',                                 string(//SimpleResult[not(@deviceclass) or contains(@deviceclass,'voice')]/@lang),     $mode,     @root,                                 'semantics/1.0',     '',     .        )    "/>
                </xsl:for-each>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimpleTable[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="containerPos"/>

	<xsl:variable name="id">
	    <xsl:call-template name="MakeId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<xsl:variable name="next">
	    <xsl:call-template name="NextDialogId">
		<xsl:with-param name="type">Dialog</xsl:with-param>
	    </xsl:call-template>
	</xsl:variable>

	<form id="{$id}">
	    <xsl:apply-templates select="SimpleBind">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessLinkActions">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="       SimpleTableHeader/SimpleCol/SimpleTextItem|       SimpleTableBody/SimpleRow/SimpleCol/SimpleTextItem   " mode="handler">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:apply-templates select="../SimpleBind">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>

	    <xsl:call-template name="ProcessParentLinksAndCatchs">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:call-template>

	    <xsl:variable name="tableDummyVar">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">TableDummyVar</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <field name="{$tableDummyVar}">
		<catch event="noinput">
		    <assign name="{$tableDummyVar}" expr="''"/>
		    <reprompt/>

		    <xsl:if test="not(position()=last())">
			<goto next="#{$next}"/>
		    </xsl:if>
		</catch>

		<prompt timeout="50ms">
		    <xsl:apply-templates select="        SimpleTableHeader |        SimpleTableBody    ">
			<xsl:with-param name="id" select="$id"/>
		    </xsl:apply-templates>
		</prompt>
	    </field>

	    <xsl:call-template name="AddTimer">
		<xsl:with-param name="containerPos" select="$containerPos"/>
	    </xsl:call-template>

	    <xsl:if test="not(position()=last())">

		

		<block>
		    <goto next="#{$next}"/>
		</block>
	    </xsl:if>
	</form>
    </xsl:template>

    <xsl:template name="MakeBreak">
	<xsl:param name="msecs"/>
	<break>
	    <xsl:choose>
		<xsl:when test="$VXMLVersion='1.0'">
		    <xsl:attribute name="msecs">
			<xsl:value-of select="$msecs"/>
		    </xsl:attribute>
		</xsl:when>

		<xsl:otherwise>
		    <xsl:attribute name="time">
			<xsl:value-of select="concat($msecs,'ms')"/>
		    </xsl:attribute>
		</xsl:otherwise>
	    </xsl:choose>
	</break>
    </xsl:template>

    

    <xsl:template match="SimpleTableHeader[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="id"/>

	<xsl:value-of select="$space"/>
	<xsl:value-of select="$localTableHeader"/>
	<xsl:value-of select="$space"/>
	




	<xsl:apply-templates select="SimpleCol">
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    

    <xsl:template match="SimpleTableBody[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="id"/>

	<xsl:value-of select="$space"/>
	<xsl:value-of select="$localTableRows"/>
	<xsl:value-of select="$space"/>
	




	<xsl:apply-templates select="SimpleRow">
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    

    <xsl:template match="SimpleRow[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="id"/>

	<xsl:apply-templates select="SimpleCol">
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
	





    </xsl:template>

    

    <xsl:template match="SimpleCol[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:param name="id"/>

	<xsl:call-template name="RenderFullOutput">
	    <xsl:with-param name="formTarget" select="''"/>
	    <xsl:with-param name="formLocalInputs" select="''"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:call-template>
	<break size="small"/>
	
	





    </xsl:template>

    

    <xsl:template match="      SimpleHref[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]  ">
	<xsl:call-template name="RenderOutput"/>
    </xsl:template>

    

    <xsl:template match="      *[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="handler">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:choose>
	    <xsl:when test="name(.)='SimpleHref'">
		<xsl:if test="    not(@mimetype) or    contains($acceptedMIMETypes,concat($space,@mimetype,$space))       ">
		    <xsl:variable name="event">
			<xsl:call-template name="MakeScreech">
			    <xsl:with-param name="type">HrefEvent</xsl:with-param>
			</xsl:call-template>
		    </xsl:variable>

		    <link event="{$event}">
			<xsl:apply-templates select="SimpleGrammar | SimpleDTMF">
			    <xsl:with-param name="name" select="''"/>
			    <xsl:with-param name="context" select="'link'"/>
			</xsl:apply-templates>

			<xsl:if test="not(SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')])">
			    <xsl:variable name="triggeringPhrase">
				<xsl:call-template name="FlattenText"/>
			    </xsl:variable>

			    <xsl:call-template name="MakeGrammar">
				<xsl:with-param name="text" select="$triggeringPhrase"/>
				<xsl:with-param name="context" select="'link'"/>
				<xsl:with-param name="id" select="'Handler'"/>
			    </xsl:call-template>
			</xsl:if>
		    </link>

		    <catch event="{$event}">
			<xsl:call-template name="Transition">
			    <xsl:with-param name="formTarget" select="$formTarget"/>
			    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
			</xsl:call-template>
		    </catch>
		</xsl:if>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:apply-templates select="*" mode="handler">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="      *[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="hrefInMenu">
	<xsl:param name="id"/>

	<xsl:choose>
	    <xsl:when test="name(.)='SimpleHref'">
		<xsl:if test="    not(@mimetype) or    contains($acceptedMIMETypes,concat($space,@mimetype,$space))       ">
		    <xsl:variable name="triggeringPhrase">
			<xsl:call-template name="FlattenText"/>
		    </xsl:variable>

		    <xsl:variable name="event">
			<xsl:call-template name="MakeScreech">
			    <xsl:with-param name="type">HrefEvent</xsl:with-param>
			</xsl:call-template>
		    </xsl:variable>

		    <choice event="{$event}">
			<xsl:apply-templates select="SimpleGrammar | SimpleDTMF">
			    <xsl:with-param name="name" select="''"/>
			    <xsl:with-param name="context" select="'choice'"/>
			</xsl:apply-templates>

			<xsl:if test="not(SimpleGrammar[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')])">
			    <xsl:value-of select="translate($triggeringPhrase,'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz')"/>

			</xsl:if>
		    </choice>

		    <catch event="{$event}">
			<xsl:call-template name="Transition">
			    <xsl:with-param name="id" select="$id"/>
			    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
			</xsl:call-template>
		    </catch>
		</xsl:if>
	    </xsl:when>

	    <xsl:otherwise>
		<xsl:apply-templates select="*" mode="hrefInMenu">
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
	    </xsl:otherwise>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimpleMeta[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<meta>
	    <xsl:if test="@name">
		<xsl:attribute name="name">
		    <xsl:value-of select="@name"/>
		</xsl:attribute>
	    </xsl:if>
	    <xsl:if test="@content">
		<xsl:attribute name="content">
		    <xsl:value-of select="@content"/>
		</xsl:attribute>
	    </xsl:if>

	    <xsl:if test="@http_equiv">
		<xsl:attribute name="http_equiv">
		    <xsl:value-of select="@http_equiv"/>
		</xsl:attribute>
	    </xsl:if>
	</meta>
    </xsl:template>

    

    <xsl:template match="SimpleTimer">
	<block>
	    <xsl:call-template name="Transition">
		<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
	    </xsl:call-template>
	</block>
    </xsl:template>

    

    <xsl:template match="SimpleEmail[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:value-of select="$localEmail"/>
	<xsl:value-of select="$space"/>
	<xsl:call-template name="RenderOutput"/>
	<xsl:value-of select="$space"/>
	<xsl:choose>
	    <xsl:when test="@addr">
		<xsl:value-of select="@addr"/>
		<xsl:value-of select="$space"/>
	    </xsl:when>

	    <xsl:when test="@target">
		<xsl:value-of select="@target"/>
		<xsl:value-of select="$space"/>
	    </xsl:when>
	</xsl:choose>
    </xsl:template>

    

    <xsl:template match="SimplePhone[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	<xsl:value-of select="$localPhoneNumber"/>
	<xsl:value-of select="$space"/>
	<xsl:call-template name="RenderOutput"/>
	<xsl:value-of select="$space"/>

	<xsl:element name="{$sayasElement}">
	    <xsl:attribute name="{$sayasType}">
	        <xsl:call-template name="CoercedSayAsClass">
		    <xsl:with-param name="class" select="'phone'"/>
		    <xsl:with-param name="version" select="$VXMLVersion"/>
		</xsl:call-template>
	    </xsl:attribute>

	    <xsl:choose>
		<xsl:when test="@dest">
		    <xsl:value-of select="@dest"/>
		</xsl:when>

		<xsl:when test="@number">
		    <xsl:value-of select="@number"/>
		</xsl:when>

		<xsl:when test="@target">
		    <xsl:value-of select="@target"/>
		</xsl:when>
	    </xsl:choose>
	</xsl:element>

	<xsl:value-of select="$space"/>
    </xsl:template>

    

    <xsl:template match="      SimpleContainer/SimplePhone[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]  "/>

    

    <xsl:template match="SimpleProperty[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	

	<xsl:if test="   not(       contains($voiceProperties,concat($space,@name,$space)) or       starts-with(@name,'com.oracle.oas.voice.')   )      ">
	    <property>
		<xsl:if test="@name">
		    <xsl:attribute name="name">
			<xsl:value-of select="@name"/>
		    </xsl:attribute>
		</xsl:if>

		<xsl:if test="@value">
		    <xsl:attribute name="value">
			<xsl:value-of select="@value"/>
		    </xsl:attribute>
		</xsl:if>
	    </property>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleStrong[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:apply-templates/>
    </xsl:template>

    

    <xsl:template match="      SimpleSpan[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:apply-templates/>
    </xsl:template>

    

    <xsl:template match="      SimpleUnderline[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:apply-templates/>
    </xsl:template>

    

    <xsl:template name="MakeBindCatchs">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:for-each select="   SimpleMatch[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]/   SimpleEvent[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ][       @type   ]      ">
	    <catch event="{@type}">
		<xsl:if test="@count">
		    <xsl:attribute name="count">
			<xsl:value-of select="@count"/>
		    </xsl:attribute>
		</xsl:if>

		<xsl:apply-templates select="../../SimpleTask">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
	    </catch>
	</xsl:for-each>
    </xsl:template>

    

    <xsl:template match="      SimpleBind[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	

	<xsl:call-template name="MakeBindCatchs">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:call-template>

	

	<xsl:if test="   SimpleMatch[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]/*[       self::SimpleGrammar or       self::SimpleDTMF   ][       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]      ">
	    <xsl:variable name="event">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">Occurrence</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <link event="{$event}">
		<xsl:apply-templates select="    SimpleMatch[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/*[        self::SimpleGrammar or        self::SimpleDTMF    ][        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ">
		    <xsl:with-param name="name" select="''"/>
		    <xsl:with-param name="context" select="'link'"/>
		</xsl:apply-templates>
	    </link>

	    <catch event="{$event}">
		<xsl:apply-templates select="SimpleTask">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleBind[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="inMenu">
	<xsl:param name="id"/>

	

	<xsl:call-template name="MakeBindCatchs">
	    <xsl:with-param name="id" select="$id"/>
	</xsl:call-template>

	

	<xsl:if test="   SimpleMatch[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]/SimpleGrammar[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]      ">
	    <xsl:variable name="event">
		<xsl:call-template name="MakeScreech">
		    <xsl:with-param name="type">Occurrence</xsl:with-param>
		</xsl:call-template>
	    </xsl:variable>

	    <choice event="{$event}">
		<xsl:apply-templates select="    SimpleMatch[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]/SimpleGrammar[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ]       ">
		    <xsl:with-param name="name" select="''"/>
		    <xsl:with-param name="context" select="'choice'"/>
		</xsl:apply-templates>
	    </choice>

	    <catch event="{$event}">
		<xsl:apply-templates select="SimpleTask">
		    <xsl:with-param name="id" select="$id"/>
		</xsl:apply-templates>
	    </catch>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleBind[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="lastActions">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:if test="   SimpleMatch[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]/SimpleFinish[       not(@modality or @deviceclass) or       contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')   ]      ">
	    <xsl:apply-templates select="SimpleTask">
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleBind[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  " mode="lastTextActions">
	<xsl:param name="id"/>

	<block>
	    <xsl:apply-templates select="." mode="lastActions">
		<xsl:with-param name="formTarget" select="''"/>
		<xsl:with-param name="formLocalInputs" select="''"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>
	</block>
    </xsl:template>

    <xsl:template name="ProcessTasks">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="   SimpleGo |   SimpleTextItem |   SimpleRefresh |   SimpleClear |   SimpleReprompt |   SimpleExit |   SimpleDisconnect |   SimplePrev |   SimpleSubmit |   SimpleSwitch      ">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    

    <xsl:template match="      SimpleTask[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:call-template name="ProcessTasks">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:call-template>
    </xsl:template>

    

    <xsl:template match="      SimpleGo[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="id"/>

	<xsl:if test="   not(@mimetype) or   contains($acceptedMIMETypes,concat($space,@mimetype,$space))      ">
	    <xsl:variable name="pretarget">
		<xsl:call-template name="PreTarget"/>
	    </xsl:variable>

	    <xsl:variable name="target">
		<xsl:call-template name="Target">
		    <xsl:with-param name="formTarget" select="$formTarget"/>
		</xsl:call-template>
	    </xsl:variable>

	    <xsl:if test="$target!=''">
		<xsl:if test="starts-with($pretarget,'callto:')">
		    <assign name="xxxxxCallBack" expr="'{$id}'"/>
		</xsl:if>

		<goto next="{$target}">
		    <xsl:call-template name="AddCaching"/>
		    <xsl:call-template name="AddFetchAudio">
			<xsl:with-param name="fetchaudio" select="@fetchaudio"/>
		    </xsl:call-template>
		</goto>
	    </xsl:if>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleClear[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:if test="SimpleName[not(@modality or @deviceclass) or contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')]">
	    <xsl:for-each select="       SimpleName[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ">
		<assign name="{@name}" expr="''"/>
	    </xsl:for-each>

	    <clear>
		<xsl:attribute name="namelist">
		    <xsl:for-each select="        SimpleName[     not(@modality or @deviceclass) or     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')        ]    ">
			<xsl:text>xxxxxLocalVar_</xsl:text><xsl:value-of select="concat(@name,$space)"/>
		    </xsl:for-each>
		</xsl:attribute>
	    </clear>
	</xsl:if>
    </xsl:template>

    

    <xsl:template match="      SimpleRefresh[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<clear/>
    </xsl:template>

    

    <xsl:template match="      SimpleReprompt[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<reprompt/>
    </xsl:template>

    

    <xsl:template match="      SimpleExit[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<exit/>
    </xsl:template>

    

    <xsl:template match="      SimpleDisconnect[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<disconnect/>
    </xsl:template>

    

    <xsl:template match="      SimpleSubmit[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>

	<xsl:choose>
	    <xsl:when test="starts-with(@static_target,'log:')">
		<xsl:if test="$VXMLVersion != '1.0'">
	            <log>
		        <xsl:for-each select="SimpleAssign[@name='label']">
		            <xsl:attribute name="label">
			        <xsl:value-of select="string(.)"/>
			    </xsl:attribute>
		        </xsl:for-each>

		        <xsl:for-each select="SimpleAssign[@name='expr']">
		            <xsl:attribute name="expr">
			        <xsl:call-template name="TextAndValuesToECMAScript"/>
			    </xsl:attribute>
		        </xsl:for-each>

		        <xsl:for-each select="SimpleAssign[@name='contents'][position()=last()]">
			    <xsl:apply-templates select="text()|SimpleValue"/>
		        </xsl:for-each>
	            </log>
		</xsl:if>
	    </xsl:when>

            <xsl:when test="                     not(@mimetype) or                     contains($acceptedMIMETypes,concat($space,@mimetype,$space))                 ">
                <xsl:variable name="target">
                    <xsl:call-template name="Target">
                        <xsl:with-param name="formTarget" select="$formTarget"/>
                    </xsl:call-template>
                </xsl:variable>
    
                <xsl:if test="$target!=''">
                    <xsl:apply-templates select="SimpleAssign"/>
    
                    <xsl:choose>
                        <xsl:when test="starts-with($target,'#')">
                            <goto next="{$target}">
                                <xsl:call-template name="AddCaching"/>
                                <xsl:call-template name="AddFetchAudio">
                                    <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
                                </xsl:call-template>
                            </goto>
                        </xsl:when>
    
                        <xsl:otherwise>
                            <xsl:variable name="namelist">
                                <xsl:choose>
                                    <xsl:when test="                                             SimpleName[                                                 not(@modality or @deviceclass) or                                                 contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')                                             ]                                         ">
                                        <xsl:for-each select="                                                 SimpleName[                                                     not(@modality or @deviceclass) or                                                     contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')                                                 ]                                             ">
                                            <xsl:value-of select="concat(@name,$space)"/>
                                        </xsl:for-each>
                                    </xsl:when>
    
                                    <xsl:otherwise>
    
                                        
    
                                        <xsl:value-of select="$formLocalInputs"/>
                                    </xsl:otherwise>
                                </xsl:choose>
    
                                <xsl:if test="@name">
                                    <xsl:value-of select="concat($space,@name)"/>
                                </xsl:if>
                            </xsl:variable>
    
                            <xsl:choose>
                                <xsl:when test="$namelist=''">
                                    <goto next="{$target}">
                                        <xsl:call-template name="AddCaching"/>
                                        <xsl:call-template name="AddFetchAudio">
                                            <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
                                        </xsl:call-template>
                                    </goto>
                                </xsl:when>
    
                                <xsl:otherwise>
                                    <xsl:if test="@name">
                                        <var name="{@name}">
                                            <xsl:attribute name="expr">
                                                <xsl:text>'</xsl:text>
                                                    <xsl:if test="@value">
                                                        <xsl:value-of select="@value"/>
                                                    </xsl:if>
                                                <xsl:text>'</xsl:text>
                                            </xsl:attribute>
                                        </var>
                                    </xsl:if>
    
                                    <submit next="{$target}">
                                        <xsl:call-template name="AddCaching"/>
                                        <xsl:call-template name="AddEncType"/>
                                        <xsl:call-template name="AddFetchAudio">
                                            <xsl:with-param name="fetchaudio" select="@fetchaudio"/>
                                        </xsl:call-template>
    
                                        <xsl:if test="@method">
                                            <xsl:attribute name="method">
                                                <xsl:value-of select="@method"/>
                                            </xsl:attribute>
                                        </xsl:if>
    
                                        <xsl:attribute name="namelist">
                                            <xsl:value-of select="$namelist"/>
                                        </xsl:attribute>
                                    </submit>
                                </xsl:otherwise>
                            </xsl:choose>
                        </xsl:otherwise>
                    </xsl:choose>
                </xsl:if>
            </xsl:when>
        </xsl:choose>
    </xsl:template>

    

    <xsl:template match="      SimplePrev[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="id"/>

	<xsl:apply-templates select="SimpleGo">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:apply-templates>
    </xsl:template>

    

    <xsl:template match="      SimpleSwitch[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:variable name="switchVar">
	    <xsl:value-of select="@name"/>
	</xsl:variable>

	<if>
	    <xsl:attribute name="cond">
		<xsl:value-of select="'(new String('"/>
		<xsl:value-of select="$switchVar"/>
		<xsl:value-of select="')) == '"/><xsl:text>'</xsl:text>
		<xsl:value-of select="    SimpleCase[        not(@modality or @deviceclass) or        contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')    ][        position()=1    ]/@value       "/>
		<xsl:text>'</xsl:text>
	    </xsl:attribute>

	    <xsl:apply-templates select="       SimpleCase[    not(@modality or @deviceclass) or    contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')       ]   ">
		<xsl:with-param name="switchVar" select="$switchVar"/>
		<xsl:with-param name="formTarget" select="$formTarget"/>
		<xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
		<xsl:with-param name="id" select="$id"/>
	    </xsl:apply-templates>
	</if>
    </xsl:template>

    

    <xsl:template match="      SimpleCase[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<xsl:param name="switchVar"/>
	<xsl:param name="formTarget"/>
	<xsl:param name="formLocalInputs"/>
	<xsl:param name="id"/>

	<xsl:if test="position()!=1">
	    <elseif>
		<xsl:attribute name="cond">
		    <xsl:value-of select="'(new String('"/>
		    <xsl:value-of select="$switchVar"/>
		    <xsl:value-of select="')) == '"/><xsl:text>'</xsl:text>
		    <xsl:value-of select="@value"/>
		    <xsl:text>'</xsl:text>
		</xsl:attribute>
	    </elseif>
	</xsl:if>

	<xsl:call-template name="ProcessTasks">
	    <xsl:with-param name="formTarget" select="$formTarget"/>
	    <xsl:with-param name="formLocalInputs" select="$formLocalInputs"/>
	    <xsl:with-param name="id" select="$id"/>
	</xsl:call-template>
    </xsl:template>

    <xsl:template name="TextAndValuesToECMAScript">
        <xsl:for-each select="text() | SimpleValue">
            <xsl:if test="position()!=1">
                <xsl:text>+</xsl:text>
            </xsl:if>

            <xsl:choose>
                <xsl:when test="name(.)='SimpleValue'">
                    <xsl:call-template name="NameAttrToExpr"/>
                </xsl:when>

                <xsl:otherwise>
                    <xsl:text>'</xsl:text>
                    <xsl:value-of select="string(.)"/>
                    <xsl:text>'</xsl:text>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:for-each>
    </xsl:template>

    

    <xsl:template match="      SimpleAssign[   not(@modality or @deviceclass) or   contains(@deviceclass,'voice') or contains(@modality,'voice') or contains(@modality,'audio')      ]  ">
	<assign name="{@name}">
	    <xsl:attribute name="expr">
	        <xsl:call-template name="TextAndValuesToECMAScript"/>
	    </xsl:attribute>
	</assign>
    </xsl:template>
</xsl:stylesheet>
