import { Return as ReturnActions } from '../constants/actionTypes';
import { ServiceBase } from './serviceBase';
import Endpoints, { formatUrl } from '../constants/endpoints';

export class ReturnMServices extends ServiceBase {

    getReturnMList( token, showType = '', searchKey = '', pageNum = 1, pageSize = 10000 ) {
        return this.request({
          url:  Endpoints.GetAgentMarker,
          method: 'post',
          params: {
            token,
            showType,
            searchKey,
            pageNum,
            pageSize
          },
          actions: {
            request: ReturnActions.GETAGENTMARKER_REQUEST,
            success: ReturnActions.GETAGENTMARKER_SUCCESS,
            failure: ReturnActions.GETAGENTMARKER_FAILURE
          }
        });
    }
}