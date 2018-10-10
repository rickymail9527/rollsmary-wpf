import {SunFinancial as SunFinancialActions} from "../constants/actionTypes";

const initialState = {
  remainTime: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isFetching: null
  },
  verifyResult: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isPosting: null
  },
  resetOTPResult: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isPosting: null
  }
  
};

export default (state = initialState, action) => {
  switch (action.type) {
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_REQUEST:
      return { ...state, isFetchingRemainTime: true, remainTime: { params: action.params,isFetching:true,isSuccess:null, response: null, error: null } };
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_SUCCESS:
      return { ...state, isFetchingRemainTime: false, remainTime: { ...state.remainTime,isFetching:false, isSuccess:true,response: action.response } };
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_FAIL:
      return { ...state, isFetchingRemainTime: false, remainTime: { ...state.remainTime,isFetching:false, isSuccess:false, error: action.error } };
    case SunFinancialActions.POST_VERIFY_DATA_REQUEST:
      return { ...state, isPostingVerifyData: true, verifyResult: { params: action.params, isPosting:true, isSuccess:null,response: null, error: null } };
    case SunFinancialActions.POST_VERIFY_DATA_SUCCESS:
      return { ...state, isPostingVerifyData: false, verifyResult: { ...state.verifyResult,isPosting:false,isSuccess:true, response: action.response } };
    case SunFinancialActions.POST_VERIFY_DATA_FAIL:
      return { ...state, isPostingVerifyData: false, verifyResult: { ...state.verifyResult,isPosting:false, isSuccess:false, error: action.error } };
    case SunFinancialActions.RESET_OTP_REQUEST:
      return { ...state, isResettingOTP: true, resetOTPResult: { params: action.params,isPosting:true,  response: null, error: null } };
    case SunFinancialActions.RESET_OTP_SUCCESS:
      return { ...state, isResettingOTP: false, resetOTPResult: { ...state.resetOTPResult,isPosting:false, isSuccess:true, response: action.response } };
    case SunFinancialActions.RESET_OTP_FAIL:
      return { ...state, isResettingOTP: false, resetOTPResult: { ...state.resetOTPResult,isPosting:false, isSuccess:false, error: action.error } };
    default:
      return state;
  }
};
