import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root } from "../constants/config";
import { GetAgentInfo as GetAgentInfoActions } from "../constants/actionTypes";

export function getAgentInfo(params) {
  console.log('getAgentInfo',params)

  let url = apisc_root + "/apiSC/v1/GetAgentInfo/";
  let jsonBody = {
    AgentCodeIn: params.agentCodeIn,
  };
  let config = getAPIConfig("POST",jsonBody);

  console.log('body',jsonBody)
  
  return callApi(
    url,
    config,
    getAgentInfoRequest(params),
    getAgentInfoSuccess,
    getAgentInfoFail
  );
}

function getAgentInfoRequest(params) {
  return { type: GetAgentInfoActions.GET_AGENT_INFO_REQUEST, params };
}

function getAgentInfoSuccess(response) {
  return { type: GetAgentInfoActions.GET_AGENT_INFO_SUCCESS, response };
}
function getAgentInfoFail(error) {
  return { type: GetAgentInfoActions.GET_AGENT_INFO_FAIL, error };
}