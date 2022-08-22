import {PostVerify as PostVerifyActions} from "../constants/actionTypes";

const initialState = {
    processState: 0, // 0 standby 1 process 2 success 3 fail
    request: null,
    response: null,
    error: null,
    msg:'',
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
        case PostVerifyActions.POST_VERIFY_DATA_RETRY:
            return{
                ...state,
                request : null,
                processState : 0
            }
        case PostVerifyActions.POST_VERIFY_DATA_REQUEST:
            const _request = action.params
            return { 
                ...state,
                request : _request,
                processState : 1
            };
        case PostVerifyActions.POST_VERIFY_DATA_SUCCESS:
            const _response = action.response    
            return { 
                ...state, 
                response : _response,
                error:null,
                processState : 2
        };
        case PostVerifyActions.POST_VERIFY_DATA_FAIL:
            return { 
                ...state, 
                response:null,
                error: action.error,
                processState : 3
            };
        default:
          return state;
    }
};
