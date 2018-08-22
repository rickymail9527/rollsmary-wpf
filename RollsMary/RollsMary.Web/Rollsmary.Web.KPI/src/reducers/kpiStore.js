import {Kpi as KpiActions} from "../constants/actionTypes";

const defaultState = {
    data: [],
    userId: null,
    yearMth: '',
    loading: false,   
    error: null,    
    token: '',
    tokenLoading: false,
    tokenError: null
};

export default function kpiStore(state = defaultState, action) {   
    const _result = action.data;
    switch (action.type) {
        case KpiActions.GETAGENTSUMMARYDETAIL_REQUEST:
            return {
                ...state,
                loading: true,
                error: null
            };
            
        case KpiActions.GETAGENTSUMMARYDETAIL_SUCCESS:
            return {
                ...state,                
                data: _result.Data,
                loading: false
            }

        case KpiActions.GETAGENTSUMMARYDETAIL_FAILURE:
            return {
                ...state,
                loading: false,
                error: _result
            }
            
        case KpiActions.GENTOKEN_REQUEST:
            return {
                ...state,
                tokenLoading: true,
                tokenError: null
            };
            
        case KpiActions.GENTOKEN_SUCCESS:
            return {
                ...state,                
                token: _result.token,
                tokenLoading: false,
                tokenError: _result.wMsg
            }

        case KpiActions.GENTOKEN_FAILURE:
            return {
                ...state,
                tokenLoading: false,
                tokenError: _result
            }
        default:
            return state;
    }
}