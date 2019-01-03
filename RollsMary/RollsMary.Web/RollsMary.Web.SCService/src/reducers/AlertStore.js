import { ALERT as AlertActions } from "../constants/actionTypes";

const initialState = {
  showAlertFlag: false,
};

export default (state = initialState, action) => {
  switch (action.type) {   
    case AlertActions.SHOW_ALERT:
      return { ...state, showAlertFlag: true };
    case AlertActions.HIDE_ALERT:
      return { ...state, showAlertFlag: false };
    default:
      return state;
  }
};
