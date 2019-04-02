import { SunFinance as SunFinanceActions } from "../constants/actionTypes";

const initialState = {
  counter: null,
  confirmPW: null,
  showAlertFlag: false,
  wOneTimePassword: null,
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
    case SunFinanceActions.GET_REQUESTID_REMAIN_TIME_REQUEST:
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
    case SunFinanceActions.GET_REQUESTID_REMAIN_TIME_SUCCESS:
      return {        
        ...state,
        counter: action.response.RemainTime,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          response: action.response
        }
      };
    case SunFinanceActions.GET_REQUESTID_REMAIN_TIME_FAIL:
      return {
        ...state,
        counter: null,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          error: action.error
        }
      };
    case SunFinanceActions.RESET_OTP_REQUEST:
      return {
        ...state,
        SetResetOTP: {
          params: action.params,
          isPosting: true,
          response: null,
          error: null
        }
      };
    case SunFinanceActions.RESET_OTP_SUCCESS:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: true,
          response: action.response
        }
      };
    case SunFinanceActions.RESET_OTP_FAIL:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: false,
          error: action.error
        }
      };
    case SunFinanceActions.DECREASE_COUNTER:
      return { ...state, counter: state.counter - 1 };
    case SunFinanceActions.SET_COUNTER_ID:
      return { ...state, counterID: action.id };
    case SunFinanceActions.SET_VALIDATION_CODE:
      return { ...state, validationCode: action.code };
    case SunFinanceActions.SET_FIELD_VALUE:
      return { ...state, [action.fieldName]: action.value };
    case SunFinanceActions.SHOW_ALERT:
      return { ...state, showAlertFlag: true };
    case SunFinanceActions.HIDE_ALERT:
      return { ...state, showAlertFlag: false };
    case SunFinanceActions.SET_VALIDATION_CODE_MSG:
      return { ...state, validationCodeMsg: action.value };
    default:
      return state;
  }
};
