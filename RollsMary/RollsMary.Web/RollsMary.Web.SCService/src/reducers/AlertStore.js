import { ALERT as AlertActions } from "../constants/actionTypes";

const initialState = {
  pagelock: false,
  msgheader: "",
  msg: "",
  showAlertFlag: false,
};

export default (state = initialState, action) => {
  switch (action.type) {   
    case AlertActions.PAGE_LOCK:
    return { ...state, pagelock: true, showAlertFlag: true };
    case AlertActions.SHOW_ALERT:
      return { ...state, showAlertFlag: true, msgheader: action.msgheader, msg: action.msg };
    case AlertActions.HIDE_ALERT:
      return { ...state, showAlertFlag: false, msgheader: "", msg: "" };
    default:
      return state;
  }
};
