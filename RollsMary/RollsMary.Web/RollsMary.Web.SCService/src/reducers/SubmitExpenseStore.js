import {SubmitExpense as SubmitExpenseActions} from "../constants/actionTypes";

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
        case SubmitExpenseActions.GET_BTMREQUEST_REQUEST:
            const _request = action.params
            return { 
                ...state,
                style : _request.style,
                token : _request.token,
                requestID : _request.requestID,
                error: null 
            };
        case SubmitExpenseActions.GET_BTMREQUEST_SUCCESS:
            const _response = action.response    
            return { 
                ...state, 
                currency:_response.wCurrCode,
                amount:_response.wAmount
        };
        case SubmitExpenseActions.GET_BTMREQUEST_FAIL:
            return { 
                ...state, 
                error: action
            };
        case SubmitExpenseActions.SET_VALUE:
            const _updatefield = action.params.field
            switch (_updatefield){
                case "IVRPwd": return {...state, ivrpwd: action.params.value}
                default: return state;
            }
        default:
          return state;
    }
};
