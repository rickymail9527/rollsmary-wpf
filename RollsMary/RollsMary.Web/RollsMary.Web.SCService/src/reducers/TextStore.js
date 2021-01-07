import { Text as TextActions } from "../constants/actionTypes";

const initialState = {
};

export default (state = initialState, action) => {
  switch (action.type) {
    case TextActions.SET_FIELD_VALUE:
      return { ...state, [action.fieldName]: action.value };
    default:
      return state;
  }
};
