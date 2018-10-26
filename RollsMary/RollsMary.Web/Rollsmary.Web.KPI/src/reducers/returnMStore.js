import { Return as ReturnActions } from '../constants/actionTypes';

const defaultState = {
    data: [],
    userId: null,
    yearMth: '',
    loading: false,
    error: null
};

export default function returnMStore(state = defaultState, action) {   
    const _result = action.data;
    switch (action.type) {
        case ReturnActions.GETAGENTMARKER_REQUEST:
            return {
                ...state,
                loading: true,
                error: null
            };
            
        case ReturnActions.GETAGENTMARKER_SUCCESS:
            return {
                ...state,                
                data: _result,
                loading: false
            }

        case ReturnActions.GETAGENTMARKER_FAILURE:
            return {
                ...state,                
                loading: false,
                error: _result
            }
        default:
            return state;
    }
}