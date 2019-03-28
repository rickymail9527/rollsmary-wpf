import { ALERT as AlertActions } from "../constants/actionTypes";

export function pageLock(){
  return {type: AlertActions.PAGE_LOCK};
}

export function hideAlert(){
  return {type: AlertActions.HIDE_ALERT};
}

export function showAlert(msgheader, msg){
  return {type: AlertActions.SHOW_ALERT,msgheader, msg};
}