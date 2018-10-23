import { SunFinancial as SunFinancialActions } from "../constants/actionTypes";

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
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_REQUEST:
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
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_SUCCESS:
      return {
        ...state,
        counter: 1,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          response: action.response
        }
      };
    case SunFinancialActions.GET_REQUESTID_REMAIN_TIME_FAIL:
      return {
        ...state,
        counter: null,
        GetRequestIDRemainTime: {
          ...state.remainTime,
          isFetching: false,
          error: action.error
        }
      };
    case SunFinancialActions.RESET_OTP_REQUEST:
      return {
        ...state,
        SetResetOTP: {
          params: action.params,
          isPosting: true,
          response: null,
          error: null
        }
      };
    case SunFinancialActions.RESET_OTP_SUCCESS:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: true,
          response: action.response
        }
      };
    case SunFinancialActions.RESET_OTP_FAIL:
      return {
        ...state,
        SetResetOTP: {
          ...state.resetOTPResult,
          isPosting: false,
          isSuccess: false,
          error: action.error
        }
      };
    case SunFinancialActions.DECREASE_COUNTER:
      return { ...state, counter: state.counter - 1 };
    case SunFinancialActions.SET_COUNTER_ID:
      return { ...state, counterID: action.id };
    case SunFinancialActions.SET_VALIDATION_CODE:
      return { ...state, validationCode: action.code };
    case SunFinancialActions.SET_FIELD_VALUE:
      return { ...state, [action.fieldName]: action.value };
    case SunFinancialActions.SHOW_ALERT:
      return { ...state, showAlertFlag: true };
    case SunFinancialActions.HIDE_ALERT:
      return { ...state, showAlertFlag: false };
    case SunFinancialActions.SET_VALIDATION_CODE_MSG:
      return { ...state, validationCodeMsg: action.value };
    default:
      return state;
  }
};
