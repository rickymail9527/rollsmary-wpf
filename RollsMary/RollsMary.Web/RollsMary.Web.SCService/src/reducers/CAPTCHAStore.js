import { CAPTCHA as CAPTCHAActions } from "../constants/actionTypes";

const initialState = {
  validationCode: ""
};

export default (state = initialState, action) => {
  switch (action.type) {
    case CAPTCHAActions.SET_VALIDATION_CODE:
      return { ...state, validationCode: action.code };
    case CAPTCHAActions.SET_VALIDATION_CODE_MSG:
      return { ...state, validationCodeMsg: action.value };
    default:
      return state;
  }
};
