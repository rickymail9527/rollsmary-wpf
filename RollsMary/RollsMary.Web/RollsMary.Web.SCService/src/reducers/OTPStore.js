import { OTP as OTPActions } from "../constants/actionTypes";

const initialState = {
  counter: null,
  GetRequestIDRemainTime: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isFetching: null
  },
  SetResetOTP: {
    params: null,
    response: null,
    error: null,
    isSuccess: null,
    isPosting: null
  }
};

export default (state = initialState, action) => {
  switch (action.type) {
    case OTPActions.RESET_OTP_REQUEST:
      return {
        ...state,
        SetResetOTP: {
          params: action.params,
          isPosting: true,
          response: null,
          error: null
        }
      };
    case OTPActions.RESET_OTP_SUCCESS:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: true,
          response: action.response
        }
      };
    case OTPActions.RESET_OTP_FAIL:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: false,
          error: action.error
        }
      };
      case OTPActions.REMAIN_TIME_REQUEST:
      return {
        ...state,
        counter: null,
        GetRequestIDRemainTime: {
          params: action.params,
          isFetching: true,
          response: null,
          error: null
        }
      };
    case OTPActions.REMAIN_TIME_SUCCESS:
      return {
        ...state,
        counter: action.response.RemainTime,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          response: action.response
        }
      };
    case OTPActions.REMAIN_TIME_FAIL:
      return {
        ...state,
        counter: null,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          error: action.error
        }
      };
    
    case OTPActions.DECREASE_COUNTER:
      return { ...state, counter: state.counter - 1 };
    case OTPActions.SET_COUNTER_ID:
      return { ...state, counterID: action.id };
    default:
      return state;
  }
};
