import { GET_BTMREQUEST as GET_BTMREQUESTActions} from "../constants/actionTypes";

const initialState = {
    // licenseKey: null,
    style:null,
    token:null,
    requestID: null,
    currency:null,
    amount:null,
    ivrpwd:'',
    error: null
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
        case GET_BTMREQUESTActions.REQUEST:
            const _request = action.params
            return { 
                ...state,
                style : _request.style,
                token : _request.token,
                requestID : _request.requestID,
                error: null 
            };
        case GET_BTMREQUESTActions.SUCCESS:
            const _response = action.response    
            return { 
                ...state, 
                currency:_response.wCurrCode,
                amount:_response.wAmount
        };
        case GET_BTMREQUESTActions.FAIL:
            return { 
                ...state, 
                error: action
            };
        default:
          return state;
    }
};
