({
	doInit : function(component, event, helper) { 
        
        var navService = component.find("navService");
        var pageRef = component.get("v.pageReference");
        var state = pageRef.state; // state holds any query params
        var base64Context = state.inContextOfRef;
		
        if (base64Context.startsWith("1\.")) {
            base64Context = base64Context.substring(2);
        }
       
        var addressableContext = JSON.parse(window.atob(base64Context));
       
       
        navService.navigate({
            type: 'standard__component',
            attributes: {
                componentName: 'vlocity_cmt__vlocityLWCOmniWrapper'
            },
            state: {
                c__ContextId : addressableContext.attributes.recordId,
                c__target: 'c:cRTContactScreenEnglish',
                c__layout: 'lightning', // or 'newport'
                c__tabIcon: 'custom:custom18',
                c__tabLabel: 'New Contact'
            }
        }, true)
        
    } 
})