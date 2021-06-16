import { Develop as DevelopActions } from '../constants/actionTypes';
import { ServiceBase } from './serviceBase';
import Endpoints, { formatUrl } from '../constants/endpoints';

export class DevelopServices extends ServiceBase {

    getDevelopList( token, showType = '', searchKey = '', pageNum = 1, pageSize = 10000 ) {
        return this.request({
          url:  Endpoints.GetAgentInLost,
          method: 'post',
          params: {
            token,
            showType,
            searchKey,
            pageNum,
            pageSize
          },
          actions: {
            request: DevelopActions.GETAGENTINLOST_REQUEST,
            success: DevelopActions.GETAGENTINLOST_SUCCESS,
            failure: DevelopActions.GETAGENTINLOST_FAILURE
          }
        });
    }
}