import { GetAgentInfo as GetAgentInfoActions } from "../constants/actionTypes";

const initialState = {
  processState: 0, // 0 standby 1 process 2 success 3 fail
  request: null,
  response: null,
  error: null,
  msg: ""
};

export default (state = initialState, action) => {
  // console.log('-----------------------------')
  // console.log('start')
  // console.log(state.sys_source)
  // console.log(state.requestID)
  // console.log(action.type)
  // console.log(action.response);
  // console.log('end')
  // console.log('-----------------------------')

  switch (action.type) {
    case GetAgentInfoActions.GET_AGENT_INFO_REQUEST:
      const _request = action.params;
      return {
        ...state,
        request: _request,
        processState: 1
      };
    case GetAgentInfoActions.GET_AGENT_INFO_SUCCESS:
      const _response = action.response;
      return {
        ...state,
        response: _response,
        error: null,
        processState: 2
      };
    case GetAgentInfoActions.GET_AGENT_INFO_FAIL:
      return {
        ...state,
        response: null,
        error: action.error,
        processState: 3
      };
    default:
      return state;
  }
};
