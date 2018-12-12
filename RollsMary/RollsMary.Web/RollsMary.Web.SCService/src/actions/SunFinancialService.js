import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root, apitg_root,getLicenseKey } from "../constants/config";
import { SunFinancial as SunFinancialActions } from "../constants/actionTypes";

export function getRequestIDRemainTime(params) {
  //const url = api_root + "/api/v1/ScService/GetRequestIDRemainTime";
  let url;
  switch (params.sys_source) {
    case "SUN":
      url = apisc_root + "/apiSC/v1/GetRequestIDRemainTime/";
      break;
    case "TG":
    case "SUNTRIP":
      url = apitg_root + "/apiTG/v1/GetRequestIDRemainTime/";
      break;
    default:
  }

  let jsonBody = {
    RequestID: params.RequestID,
  };

  console.log(url);

  let config = getAPIConfig("POST", jsonBody);

  return callApi(
    url,
    config,
    getRequestIDRemainTimeRequest(params),
    getRequestIDRemainTimeSuccess,
    getRequestIDRemainTimeFail
  );
}

function getRequestIDRemainTimeRequest(params) {
  return {
    type: SunFinancialActions.GET_REQUESTID_REMAIN_TIME_REQUEST,
    params
  };
}

function getRequestIDRemainTimeSuccess(response) {
  return {
    type: SunFinancialActions.GET_REQUESTID_REMAIN_TIME_SUCCESS,
    response
  };
}
function getRequestIDRemainTimeFail(error) {
  return { type: SunFinancialActions.GET_REQUESTID_REMAIN_TIME_FAIL, error };
}

export function resetOTP(params) {
  let url = apisc_root + "/apiSC/v1/SetResetOTP/";
  let jsonBody = {
    license_key: getLicenseKey(params.sys_source),
    sys_source: params.sys_source,
    wRequestID: params.requestId
  };

  url+='?pData='+JSON.stringify(jsonBody);
  //console.log(url);

  let config = getAPIConfig("POST", '');
  //console.log("SetResetOTP");
  return callApi(
    url,
    config,
    resetOTPRequest(params),
    resetOTPSuccess,
    resetOTPFail
  );
}

function resetOTPRequest(params) {
  return { type: SunFinancialActions.RESET_OTP_REQUEST, params };
}

function resetOTPSuccess(response) {
  return { type: SunFinancialActions.RESET_OTP_SUCCESS, response };
}
function resetOTPFail(error) {
  return { type: SunFinancialActions.RESET_OTP_FAIL, error };
}

export function startCounter(){
  return dispatch => {
    let id=setInterval(() => {    
      dispatch(decreaseCounter());
    }, 1000); 
    dispatch(setCounterId(id));    
  }
}
function decreaseCounter(){
  return {type: SunFinancialActions.DECREASE_COUNTER};
}

function setCounterId(id){
  return {type: SunFinancialActions.SET_COUNTER_ID,id};
}

export function setValidationCode(code){
  return {type: SunFinancialActions.SET_VALIDATION_CODE,code};
}

export function setFieldValue(fieldName,value){
  return {type: SunFinancialActions.SET_FIELD_VALUE,fieldName,value};
}

export function hideAlert(){
  return {type: SunFinancialActions.HIDE_ALERT};
}

export function showAlert(){
  return {type: SunFinancialActions.SHOW_ALERT};
}

export function setValidationCodeMsg(value){
  return {type: SunFinancialActions.SET_VALIDATION_CODE_MSG,value};
}