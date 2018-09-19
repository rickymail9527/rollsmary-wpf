import {
  GET_REQUESTID_REMAIN_TIME_REQUEST,
  GET_REQUESTID_REMAIN_TIME_SUCCESS,
  GET_REQUESTID_REMAIN_TIME_FAIL,
  POST_VERIFY_DATA_FAIL,
  POST_VERIFY_DATA_REQUEST,
  POST_VERIFY_DATA_SUCCESS,
  RESET_OTP_REQUEST,
  RESET_OTP_SUCCESS,
  RESET_OTP_FAIL
} from "../actions/SunFinancialService";

import {initialState} from "../constants/config"

export default (state = initialState, action) => {
  switch (action.type) {
    case GET_REQUESTID_REMAIN_TIME_REQUEST:
      return { ...state, isFetchingRemainTime: true, remainTime: { params: action.params,isFetching:true,isSuccess:null, response: null, error: null } };
    case GET_REQUESTID_REMAIN_TIME_SUCCESS:
      return { ...state, isFetchingRemainTime: false, remainTime: { ...state.remainTime,isFetching:false, isSuccess:true,response: action.response } };
    case GET_REQUESTID_REMAIN_TIME_FAIL:
      return { ...state, isFetchingRemainTime: false, remainTime: { ...state.remainTime,isFetching:false, isSuccess:false, error: action.error } };
    case POST_VERIFY_DATA_REQUEST:
      return { ...state, isPostingVerifyData: true, verifyResult: { params: action.params, isPosting:true, isSuccess:null,response: null, error: null } };
    case POST_VERIFY_DATA_SUCCESS:
      return { ...state, isPostingVerifyData: false, verifyResult: { ...state.verifyResult,isPosting:false,isSuccess:true, response: action.response } };
    case POST_VERIFY_DATA_FAIL:
      return { ...state, isPostingVerifyData: false, verifyResult: { ...state.verifyResult,isPosting:false, isSuccess:false, error: action.error } };
    case RESET_OTP_REQUEST:
      return { ...state, isResettingOTP: true, resetOTPResult: { params: action.params,isPosting:true,  response: null, error: null } };
    case RESET_OTP_SUCCESS:
      return { ...state, isResettingOTP: false, resetOTPResult: { ...state.resetOTPResult,isPosting:false, isSuccess:true, response: action.response } };
    case RESET_OTP_FAIL:
      return { ...state, isResettingOTP: false, resetOTPResult: { ...state.resetOTPResult,isPosting:false, isSuccess:false, error: action.error } };
    default:
      return state;
  }
};
