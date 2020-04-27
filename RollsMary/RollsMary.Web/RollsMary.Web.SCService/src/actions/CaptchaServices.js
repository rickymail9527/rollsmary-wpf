import { CAPTCHA as CAPTCHAActions } from "../constants/actionTypes";


export function setValidationCode(code){
  return {type: CAPTCHAActions.SET_VALIDATION_CODE,code};
}

export function setValidationCodeMsg(value){
  return {type: CAPTCHAActions.SET_VALIDATION_CODE_MSG,value};
}