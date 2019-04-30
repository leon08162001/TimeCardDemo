  function moveOption(fromID,toID){
      var from = document.getElementById(fromID);
      var to = document.getElementById(toID);
      for ( var i = 0 ;i < from.options.length;i ++ ) {
          if (from.options[i].selected){
              to.appendChild(from.options[i]);
              i--;
          }
      }
      sortItem(toID);
  }  
  
  function sortItem(obj){
      var sel = document.getElementById(obj);
      var selLength = sel.options.length;
      var arr = new Array();
      var arrLength;
      var chk = false;
      
      if(selLength == 0){
          return false;
      }
    
      for (var i = 0 ;i < selLength;i ++ ){
          if(sel.options[i].value=="ALL"){
              chk = true;
              continue;
          }
          
          arr[i] = sel.options[i];
      }
    
      arrLength = arr.length;
      arr.sort(fnSortByText);
      
      while(selLength> 0){
          sel.remove(0);
          selLength--;
      }
    
      if(chk){
          sel.add(new Option("ALL","ALL"));
      }
    
      for (var i = 0 ;i < arrLength;i ++ ) {
          if(arr[i]==null){
              continue;
          }
          
          sel.add(new Option(arr[i].text,arr[i].value));
      }
  }    
  
  function fnSortByText(a,b) {
      var aText = a.text;
      var bText = b.text;
      
      if (aText < bText){
          return -1;
      } else if (aText > bText){
          return 1;
      } else {
          return 0;
      }
  }    
  
  function addTargetGroup(sourceSelectElementId, targetSelectElementId){
      moveOption(sourceSelectElementId, targetSelectElementId) ;      
  }
  
  function addAllTargetGroup(sourceSelectElementId, targetSelectElementId){
      var sourceGroup = document.getElementById(sourceSelectElementId).options ; 
      
      for (var x = 0 ; x < sourceGroup.length ; x++){
            sourceGroup[x].selected = true ;
      }  
      
      moveOption(sourceSelectElementId, targetSelectElementId) ;
  }
  
  function deleteTargetGroup(sourceSelectElementId, targetSelectElementId){
      moveOption(targetSelectElementId, sourceSelectElementId) ;
  }
  
  function deleteAllTargetGroup(sourceSelectElementId, targetSelectElementId){
      var targetGroup = document.getElementById(targetSelectElementId).options ; 
      
      for (var x = 0 ; x < targetGroup.length ; x++){
            targetGroup[x].selected = true ;
      }  
      
      moveOption(targetSelectElementId, sourceSelectElementId) ;  
  }    
  
  function checkEnterUserId(userIdElementId, userIdMsgElementId) {
      var isValidUserId = true ;  
      var userId = document.getElementById(userIdElementId).value ;
      var msg = "" ;      
      var xmlhttp ;      
      var url = "./userMaintain.do?command=checkUserIdExist&enterUserId=" + userId ;      
      var useAjax = false ;
      Session.set("isUserIdExist", null) ;
      
      
      if ( userId.length < 3 ){
          isValidUserId = false ;
          msg = "Length of user id must be at least 3 characters" ;
      } else if (userId.substr(1,1).search(/[0-9]{1,1}/)>0){      
          isValidUserId = false ;
          msg = "First character of user name cannot be a number" ;
      } else {
          useAjax = true ;
          if (window.XMLHttpRequest){// code for IE7+, Firefox, Chrome, Opera, Safari
              xmlhttp = new XMLHttpRequest();
              
          } else {// code for IE6, IE5
              xmlhttp=new ActiveXObject("Microsoft.XMLHTTP");
          }                    
          
          xmlhttp.onreadystatechange = function(){
              if (this.readyState==4){                   
                  if(this.status == 200){            
                      var isUserIdExist = this.responseText ;
                      Session.set("isUserIdExist", isUserIdExist) ;                                                               
                  } 
              }               
          }       
          xmlhttp.open("GET",url,false);
          xmlhttp.send(null);                    
      }         
      
      if (useAjax){
          if (Session.get("isUserIdExist")=="Y"){
              isValidUserId = false ;
              msg = "User ID already exists" ;
          } else if (Session.get("isUserIdExist")==null){
              isValidUserId = false ;
              msg = "Ajax not response first" ;          
          }
      }
            
      document.getElementById(userIdMsgElementId).innerHTML = msg.toString() ;      
      return createMsgObj(isValidUserId, msg) ;     
  }    
  
  function checkUserPwd(userPwdElementId, userPwdMsgElementId) {    
      var isValidUserPwd = true ;
      var msg = "" ;
      var newPassword = document.getElementById(userPwdElementId).value ;
      
      var minNumberofChars = 8 ;
      var maxNumberofChars = 20 ;      
      
      if (newPassword.length < minNumberofChars || newPassword.length > maxNumberofChars) {
          isValidUserPwd = false ;    
          msg = "Length of password must between 8~20 characters!" ;
      }else if(newPassword.search(/[a-z]{1,}/)<0){
          isValidUserPwd = false ; 
          msg = "Password must contain at least one lower case alphabet " ;
      }else if (newPassword.search(/[A-Z]{1,}/)<0){
          isValidUserPwd = false ;          
          msg = "Password must contain at least one upper case alphabet " ;
      }else if(newPassword.search(/[0-9]{1,}/)<0){
          isValidUserPwd = false ;
          msg = "Password must contain at least one digit " ;
      }
     
     document.getElementById(userPwdMsgElementId).innerHTML = msg.toString() ;     
     return createMsgObj(isValidUserPwd, msg) ;
      
  }  
  
  function checkConfirmPwd(userPwdElementId, confirmPwdElementId, confirmPwdMsgElementId) {    
    var userPwd = document.getElementById(userPwdElementId).value ;
    var confirmPwd = document.getElementById(confirmPwdElementId).value ;
    
    var isValidConfirmPwd = true ;
    var msg = "" ;
    
    if (userPwd != confirmPwd || userPwd.length <=0 ){
      isValidConfirmPwd = false ;
      msg = "Password were not consistent" ;      
    }
    
    document.getElementById(confirmPwdMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidConfirmPwd, msg) ;
  }  
  
  function checkLastName(lastNameElementId, lastNameMsgElementId) {
      var isValidLastName = true ;
      var msg = "" ;
      var lastName = document.getElementById(lastNameElementId).value ;
      
      document.getElementById(lastNameMsgElementId).innerHTML = msg.toString() ;
      return createMsgObj(isValidLastName, msg) ;
  }

  function checkFirstName(firstNameElementId, firstNameMsgElementId) {
      var isValidFirstName = true ;
      var msg = "" ; 
      var firstName = document.getElementById(firstNameElementId).value ;
      
      document.getElementById(firstNameMsgElementId).innerHTML = msg.toString() ;
      return createMsgObj(isValidFirstName, msg) ;
  }

  function checkEngName(engNameElementId, engNameMsgElementId) {
      var isValidEngName = true ;
      var msg = "" ;
      var engName = document.getElementById(engNameElementId).value ;
      
      document.getElementById(engNameMsgElementId).innerHTML = msg.toString() ;
      return createMsgObj(isValidEngName, msg) ;
  }

  function checkMobilePhone(mobilePhoneElementId, mobilePhoneMsgElementId) {
      var isValidMobilePhone = true ;
      var msg = "" ; 
      var mobilePhone = document.getElementById(mobilePhoneElementId).value ; 
      
      if (mobilePhone == null){
          isValidMobilePhone = false ;
          msg = "mobile phone cannot be null" ;
      } else {
          if (mobilePhone.length<=0){
              isValidMobilePhone = false ;
              msg = "mobile phone cannot be null" ;              
          }
      }
      
      document.getElementById(mobilePhoneMsgElementId).innerHTML = msg.toString() ;
      return createMsgObj(isValidMobilePhone, msg) ;
  }

  function checkEmail(emailElementId, emailMsgElementId) {
    var isValidEmail = true;     
    var msg = "" ;
    var email = document.getElementById(emailElementId).value ;
    var emailRegEx = /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,4}$/i;
    
    if (email.search(emailRegEx) == -1) {
      isValidEmail = false ;
      msg = "invalid email format"
    }        
    
    if (email == null){
        isValidEmail = false ;
        msg = "Email cannot be null" ;
    }else{
        if (email.length<=0 ){
            isValidEmail = false ;    
            msg = "Email cannot be null" ;
        }
    }
    document.getElementById(emailMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidEmail, msg) ;
  }

  function checkSkypeAccount(skypeAccountElementId, skypeAccountMsgElementId) {
    var isValidSkypeAccount = true ;
    var msg = "" ;
    var skypeAccount = document.getElementById(skypeAccountElementId).value ;
    
    document.getElementById(skypeAccountMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidSkypeAccount, msg) ;
  }

  function checkHomePhone(homePhoneElementId, homePhoneMsgElementId) {
    var isValidHomePhone = true ;
    var msg = "" ;
    var homePhone = document.getElementById(homePhoneElementId).value ;
    
    document.getElementById(homePhoneMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidHomePhone, msg) ;
  }

  function checkEmployeeId(employeeIdElementId, employeeIdMsgElementId) {
    var isValidEmployeeId = true ;
    var msg = "" ;
    var employeeId = document.getElementById(employeeIdElementId).value ;
    
    if (employeeId.length <= 0){
        isValidEmployeeId = false ;
        msg = "Employee ID cannot be null" ;
    }    

    document.getElementById(employeeIdMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidEmployeeId, msg) ;
  }

  function checkStartDate(startDateElementId, startDateMsgElementId) {
    var isValidStartDate = true ;
    var msg = "" ;
    var startDate = document.getElementById(startDateElementId).value ; 
    
    if (startDate.length <= 0){
        isValidStartDate = false ;
        msg = "Start date cannot be null" ;
    }
    
    document.getElementById(startDateMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidStartDate, msg) ;
  }

  function checkEndDate(endDateElementId, endDateMsgElementId) {
    var isValidEndDate = true ;
    var msg = "" ;
    var endDate = document.getElementById(endDateElementId).value ;
    
    document.getElementById(endDateMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidEndDate, msg) ;
  }
  
  function checkTargetGroup(targetGroupElementId, targetGroupMsgElementId) {
    var isValidTargetGroup = true ;
    var msg = "" ;        
    var userGroupList = document.getElementById(targetGroupElementId).options ;
    
    if (userGroupList.length == null || userGroupList.length <= 0 ) {
        isValidTargetGroup = false ;
        msg = "At least 1 user group should be assigned" ;
    }
    
    document.getElementById(targetGroupMsgElementId).innerHTML = msg.toString() ;
    return createMsgObj(isValidTargetGroup, msg) ;
  }   
  
  function createMsgObj(pStatus, pMsg){
      var msgObj = { 
        "status": pStatus,
        "msg": pMsg 
      }
      
      return msgObj ;
  }    