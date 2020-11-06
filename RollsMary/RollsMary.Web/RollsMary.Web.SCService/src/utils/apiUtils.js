import fetch from "isomorphic-fetch";
import strings from "../constants/lang";

export function checkStatus(response) {
  if (!response.ok) {
    // (response.status < 200 || response.status > 300)
    const error = new Error(response.statusText);
    error.response = response;
    throw error;
  }
  return response;
}

export function parseJSON(response) {
  return response.json();
}

/**
 * A utility to call a restful service.
 *
 * @param url The restful service end point.
 * @param config The config object of the call. Can be null.
 * @param request The request action.
 * @param onRequestSuccess The callback function to create request success action.
 *                 The function expects response json payload as its argument.
 * @param onRequestFailure The callback function to create request failure action.
 *                 The function expects error as its argument.
 */
export function callApi(
  url,
  config,
  request,
  onRequestSuccess,
  onRequestFailure
) {
  return dispatch => {
    dispatch(request);

    return fetch(url, config)
      .then(checkStatus)
      .then(parseJSON)
      .then(json => {
        //console.log(json);
        //console.log(json.wSuccess!==true);
        if (json.wMsgNo === 0 || json.wSuccess) {
          dispatch(onRequestSuccess(json));
        } else {
          dispatch(onRequestFailure(json));
        }
      })
      .catch(error => {
        const response = error.response;
        //console.log(error);
        if (response === undefined) {
          dispatch(onRequestFailure(error));
        } else {
          error.status = response.status;
          error.statusText = response.statusText;
          response.text().then(text => {
            try {
              const json = JSON.parse(text);
              error.message = json.message;
            } catch (ex) {
              error.message = text;
            }
            dispatch(onRequestFailure(error));
          });
        }
      });
  };
}

export function getAPIConfig(method, jsonBody) {
  let config = {
    method: method,
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      mode: "cors"
    },
    body: JSON.stringify(jsonBody)
  };
  return config;
}

export function rtnFail(errorCode){
  switch(errorCode){
    case 999:
    case 9999:
    case 10016004:
    case 10016005:
    case 10016006:
    case 10019001:
    case 10019002:
    case 10019003:
    case 10019004:
      return true;
    default:
      return false
  }
}

export function rtnMsgTitle(wMsgNo){
  console.log('tmsg',wMsgNo)
  switch (wMsgNo) {
    case "10000026":
    case "10005002":
    case "10005007":
    case "10000027":
    case "10005003":
    case "10016011":
      return strings.av_title;
    default:
      return "";
  }
}

export function rtnMsg(wMsgNo){
  console.log('msg',strings[wMsgNo])
  if (strings[wMsgNo] === undefined) {
    return strings.timeout + " " + wMsgNo;
  } else {
    switch(wMsgNo){
      case "10000026":
      case "10005002":
      case "10005007":
      case "10000027":
      case "10005003":
        return strings.av_title;
      default:
        return strings[wMsgNo];
    }    
  }
}

