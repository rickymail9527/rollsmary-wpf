import { Kpi as KpiActions } from '../constants/actionTypes';
import { ServiceBase } from './serviceBase';
import Endpoints, { formatUrl } from '../constants/endpoints';

export class KpiServices extends ServiceBase {

    getAgentSumary( token ) {
        return this.request({
          url:  Endpoints.GetAgentSummary,
          method: 'post',
          params: {
            token
          },
          actions: {
            request: KpiActions.GETAGENTSUMMARYDETAIL_REQUEST,
            success: KpiActions.GETAGENTSUMMARYDETAIL_SUCCESS,
            failure: KpiActions.GETAGENTSUMMARYDETAIL_FAILURE
          }
        });
    }
}