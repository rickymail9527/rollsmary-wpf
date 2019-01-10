import { callApi, getAPIConfig} from "../utils/apiUtils";
import { apisc_root } from "../constants/config";
import { GET_BTMREQUEST as GET_BTMREQUESTActions} from "../constants/actionTypes";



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
    return { type: GET_BTMREQUESTActions.REQUEST, params };
}

function getBTMRequestSuccess(response) {
    return { type: GET_BTMREQUESTActions.SUCCESS, response };
}
function getBTMRequestFail(error) {
    return { type: GET_BTMREQUESTActions.FAIL, error };
}

