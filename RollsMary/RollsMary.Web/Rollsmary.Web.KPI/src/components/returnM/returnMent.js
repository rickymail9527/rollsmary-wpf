import React, { Component } from "react";
import PropTypes from "prop-types";
import Counterpart from "counterpart";
import moment from 'moment';
import {Utils} from "../../utils/utils";

import { ListGroup, 
         ListGroupItem, 
         Card, 
         CardBody, 
         CardHeader 
        } from 'reactstrap';

export default class returnMent extends Component {
    constructor( props ) {
        super( props );
    }     
    render() {
        const { returnM } = this.props; 
        let returnM_Code_Display = '';
        let returnM_CName = '';
        let returnM_NickName = null;
        let returnM_BossCName = '';
        let returnM_BossNickName = '';        
        let returnM_CurrCode = '';
        let MthSetAmt = '';
        let MthSetAmtHKD = '';
        let StandingAmt = '';
        let StandingAmtHKD = '';
        let DateTime = '--';
        let ReturnDateTime = '--';
        let StatusLang = 'unfinished';

        if ( returnM ) {
            returnM_Code_Display = returnM.wAgentCode_Display;//戶口組
            returnM_CName = returnM.wAgentCName;//戶口名
            returnM_NickName = returnM.wAgentNickName;//(戶口別名)
            returnM_BossCName = returnM.wRefNo;// M0001
            returnM_BossNickName = returnM.wAmount;//借貸額
            returnM_CurrCode = returnM.wCurrCode ? '(' + returnM.wCurrCode + ')' : '';//貨幣單位
            StandingAmt = returnM.wOutStandingAmt;//餘額
            DateTime = returnM.wCheckOutDateTime;// 借貸日期
            ReturnDateTime = returnM.wLatestReturnDateTime;// 最後回數日期

            StatusLang = returnM.wStatus === 'O' ? 'unfinished' : 'finished';//狀態 （未完成 && 已完成）
        }

        return (            
        <ListGroup>
            <ListGroupItem action>
              <Card>
                <CardHeader className="returnM_heard">
                  <div className="rectangle rectangle_n_bg row">
                    <div className="rectangle_thead col-sm-8 col-md-8 col-xs-8">
                      <div>{returnM_Code_Display}</div>
                      <div> | </div>
                      <div>{returnM_CName}</div>
                      <div> | </div>
                      <div>{returnM_BossCName}</div>
                    </div>
                    <div className="rectangle_thead_right col-sm-4 col-md-4 col-xs-4 " >
                        <div className={ StatusLang }>{Counterpart( `Kpi.${ StatusLang }` )}</div>
                    </div>
                  </div>
                </CardHeader>
                <CardBody className="returnM_list">
                  <div className="home_m dl_data">
                      <div>
                          <dl className="row">
                              <dt className=" col-sm-6 col-md-6 col-xs-6 lending">{Counterpart("Kpi.lending")} {Utils.HKDnumber(returnM_BossNickName)}{Counterpart("Kpi.thousand")} { returnM_CurrCode }</dt>
                              <dd className=" col-sm-6 col-md-6 col-xs-6 balance">{Counterpart("Kpi.remainingSum")} {Utils.HKDnumber(StandingAmt)}{Counterpart("Kpi.thousand")}</dd>
                          </dl>
                          <dl className="row lending_data">
                              <dt className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.dateBorrowing")}{ DateTime ? moment(DateTime).format('YYYY-MM-DD') : '--'}</dt>
                              <dd className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.lastCountDate")}{ReturnDateTime ? moment(ReturnDateTime).format('YYYY-MM-DD') : '--'}</dd>
                          </dl>
                      </div>
                  </div>
                </CardBody>
              </Card>
            </ListGroupItem>
          </ListGroup>
        );
    }
}

returnMent.propTypes = {    
    returnM: PropTypes.object
};
