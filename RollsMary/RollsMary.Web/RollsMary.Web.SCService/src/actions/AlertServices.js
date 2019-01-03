import { ALERT as AlertActions } from "../constants/actionTypes";

export function hideAlert(){
    return {type: AlertActions.HIDE_ALERT};
  }
  
  export function showAlert(){
    return {type: AlertActions.SHOW_ALERT};
  }