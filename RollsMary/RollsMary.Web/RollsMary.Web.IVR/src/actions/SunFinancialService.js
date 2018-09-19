import { callApi } from "../utils/apiUtils";
import { api_root } from "../constants/config";

export const GET_REQUESTID_REMAIN_TIME_REQUEST =
  "GET_REQUESTID_REMAIN_TIME_REQUEST";
export const GET_REQUESTID_REMAIN_TIME_SUCCESS =
  "GET_REQUESTID_REMAIN_TIME_SUCCESS";
export const GET_REQUESTID_REMAIN_TIME_FAIL = "GET_REQUESTID_REMAIN_TIME_FAIL";

export const POST_VERIFY_DATA_REQUEST = "POST_VERIFY_DATA_REQUEST";
export const POST_VERIFY_DATA_SUCCESS = "POST_VERIFY_DATA_SUCCESS";
export const POST_VERIFY_DATA_FAIL = "POST_VERIFY_DATA_FAIL";

export const RESET_OTP_REQUEST = "RESET_OTP_REQUEST";
export const RESET_OTP_SUCCESS = "RESET_OTP_SUCCESS";
export const RESET_OTP_FAIL = "RESET_OTP_FAIL";

function getAPIConfig(method, jsonBody) {
  let config = {
    method: method,
    headers: {
      "Content-Type": "application/json",
      mode: "cors"
    },
    body: JSON.stringify(jsonBody)
  };
  return config;
}

export function getRequestIDRemainTime(params) {
  const url = api_root + "/api/v1/ScService/GetRequestIDRemainTime";

  let jsonBody = {
    wRequestID: params.wRequestID,
    sys_source: params.sys_source
  };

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
  return { type: GET_REQUESTID_REMAIN_TIME_REQUEST, params };
}

function getRequestIDRemainTimeSuccess(response) {
  return { type: GET_REQUESTID_REMAIN_TIME_SUCCESS, response };
}
function getRequestIDRemainTimeFail(error) {
  return { type: GET_REQUESTID_REMAIN_TIME_FAIL, error };
}

export function postVerifyData(params) {
  const url = api_root + "/api/v1/ScService/Customer/Input";
  let jsonBody;
  // if (params.sys_source === "SUN") {
  //   jsonBody = {
  //     wOneTimePassword: params.wOneTimePassword,
  //     ivrPassword1: params.ivrPassword1,
  //     ivrPassword2: params.ivrPassword2,
  //     ivrPassword3: params.ivrPassword3,
  //     ivrPassword4: params.ivrPassword4,
  //     sys_source: params.sys_source,
  //     requestId: params.requestId
  //   };
  // } else {
  //   jsonBody = {
  //     wOneTimePassword: params.wOneTimePassword,
  //     sys_source: params.sys_source,
  //     requestId: params.requestId
  //   };
  // }

  switch (params.sys_source) {
    case "SUN":
      jsonBody = {
        wOneTimePassword: params.wOneTimePassword,
        ivrPassword1: params.ivrPassword1,
        ivrPassword2: params.ivrPassword2,
        ivrPassword3: params.ivrPassword3,
        ivrPassword4: params.ivrPassword4,
        sys_source: params.sys_source,
        requestId: params.requestId
      };
      break;

    case "TG":
    case "SUNTRIP":
      jsonBody = {
        wOneTimePassword: params.wOneTimePassword,
        sys_source: params.sys_source,
        requestId: params.requestId
      };
      break;

    case "BTM":
      jsonBody = {
        ivrPasswordFull: params.ivrPasswordFull,
        sys_source: params.sys_source,
        requestId: params.requestId
      };
      break;

    default:
      jsonBody = {};
  }

  let config = getAPIConfig("POST", jsonBody);
  console.log("postVerifyData");
  return callApi(
    url,
    config,
    postVerifyDataRequest(params),
    postVerifyDataSuccess,
    postVerifyDataFail
  );
}

function postVerifyDataRequest(params) {
  return { type: POST_VERIFY_DATA_REQUEST, params };
}

function postVerifyDataSuccess(response) {
  return { type: POST_VERIFY_DATA_SUCCESS, response };
}
function postVerifyDataFail(error) {
  return { type: POST_VERIFY_DATA_FAIL, error };
}

export function resetOTP(params) {
  const url = api_root + "/ScService/SetResetOTP";
  let jsonBody = {
    sys_source: params.sys_source,
    wRequestID: params.requestId
  };

  let config = getAPIConfig("POST", jsonBody);
  console.log("SetResetOTP");
  return callApi(
    url,
    config,
    resetOTPRequest(params),
    resetOTPSuccess,
    resetOTPFail
  );
}

function resetOTPRequest(params) {
  return { type: RESET_OTP_REQUEST, params };
}

function resetOTPSuccess(response) {
  return { type: RESET_OTP_SUCCESS, response };
}
function resetOTPFail(error) {
  return { type: RESET_OTP_FAIL, error };
}
