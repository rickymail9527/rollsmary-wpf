import { Develop as DevelopActions } from '../constants/actionTypes';

const defaultState = {
    data: [],
    userId: null,
    yearMth: '',
    loading: false,
    error: null
};

export default function developStore(state = defaultState, action) {   
    const _result = action.data;
    switch (action.type) {
        case DevelopActions.GETAGENTINLOST_REQUEST:
            return {
                ...state,
                loading: true,
                error: null
            };
            
        case DevelopActions.GETAGENTINLOST_SUCCESS:
            return {
                ...state,                
                data: _result,
                loading: false
            }

        case DevelopActions.GETAGENTINLOST_FAILURE:
            return {
                ...state,                
                loading: false,
                error: _result
            }
        default:
            return state;
    }
}