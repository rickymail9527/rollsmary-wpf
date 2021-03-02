import { Kpi as KpiActions } from '../constants/actionTypes';
import { ServiceBase } from './serviceBase';
import Endpoints, { formatUrl } from '../constants/endpoints';

export class GetTokenServices extends ServiceBase {

    getToken( cypher ) {
        return this.request({
          url:  Endpoints.GetToken,
          method: 'post',
          params: {
            cypher
          },
          actions: {
            request: KpiActions.GENTOKEN_REQUEST,
            success: KpiActions.GENTOKEN_SUCCESS,
            failure: KpiActions.GENTOKEN_FAILURE
          }
        });
    }
}