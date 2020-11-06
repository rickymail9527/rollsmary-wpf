import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root } from "../constants/config";
import { PostLog as PostLogActions } from "../constants/actionTypes";

export function PostLog(params) {

  const url = apisc_root + "/apiSC/v1/SetApiAuthLog/";
  let jsonBody;

  jsonBody = {
    RequestID: params.RequestID,
    ProcessID: params.ProcessID,
    QueryStr: params.QueryStr
  };

  // console.log("body", jsonBody);

  let config = getAPIConfig("POST", jsonBody);

  // console.log("SetApiAuthLog");
  // console.log("url",url)
  // console.log("config",config)

  return callApi(
    url,
    config,
    postLogDataRequest(params),
    postLogDataSuccess,
    postLogDataFail
  );
}

function postLogDataRequest(params) {
  return { type: PostLogActions.POST_LOG_DATA_REQUEST, params };
}

function postLogDataSuccess(response) {
  return { type: PostLogActions.POST_LOG_DATA_SUCCESS, response };
}

function postLogDataFail(error) {
  return { type: PostLogActions.POST_LOG_DATA_FAIL, error };
}
