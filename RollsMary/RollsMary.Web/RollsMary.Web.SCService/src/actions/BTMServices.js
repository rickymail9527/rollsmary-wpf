import {callApi, getAPIConfig} from "../utils/apiUtils";
import {apisc_root } from "../constants/config";
import {SubmitExpense as SubmitExpenseActions} from "../constants/actionTypes";



export function GetBTMRequest(params) {
    const url = apisc_root + "/apiSC/v1/GetBTMRequest/";

    let jsonBody = {
    requestID: params.requestID,
    token: params.token
    };

    let config = getAPIConfig("POST", jsonBody);
        
    // console.log(config)

    return callApi(
    url,
    config,
    getBTMRequestRequest(params),
    getBTMRequestSuccess,
    getBTMRequestFail
    );
}

function getBTMRequestRequest(params) {
    // console.log('getBTMRequestRequest')
    return { type: SubmitExpenseActions.GET_BTMREQUEST_REQUEST, params };
}

function getBTMRequestSuccess(response) {
    // console.log('getBTMRequestSuccess')
    // console.log(response)
    return { type: SubmitExpenseActions.GET_BTMREQUEST_SUCCESS, response };
}
function getBTMRequestFail(error) {
    // console.log('getBTMRequestFail')
    return { type: SubmitExpenseActions.GET_BTMREQUEST_FAIL, error };
}


export function SetValue(field, value) {
    let params = {field, value}
    return setvalueRequest(params);
}

function setvalueRequest(params) {
    return { type: SubmitExpenseActions.SET_VALUE, params };
}