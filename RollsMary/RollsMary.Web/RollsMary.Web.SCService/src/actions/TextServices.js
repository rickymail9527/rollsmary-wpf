import { Text as TextActions } from "../constants/actionTypes";

export function setFieldValue(fieldName,value){
    return {type: TextActions.SET_FIELD_VALUE,fieldName,value};
}