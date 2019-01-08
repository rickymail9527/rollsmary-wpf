import React, { Component } from "react";
import PropTypes from "prop-types";
import Counterpart from "counterpart";
import moment from 'moment';
import { ListGroup, 
         ListGroupItem,
         Card, 
         CardBody, 
         CardHeader 
        } from 'reactstrap';

export default class developEnt extends Component {
  constructor( props ) {
      super( props );
  }     
  render() {
    const { develop } = this.props;
    let Code_Display = '';
    let CName = null;
    let NickName = '';
    let BossCName = '';
    let BossNickName = '';
    let AccountType = '';
    let StayArea = '';
    let Language = '';
    let FollowTeam = '';
    let FollowMember = '';
    let PeriodInDays = '';
    let CompCName = '';
    let InDateTime = '';
    let isShowBoos = false;
    let isShowBossStyle = 'develop_thead_left_withoutBoss';
    if ( develop ) {
      Code_Display = develop.wAgentCode_Display;//戶口組
      CName = develop.wAgentCName;//戶口名
      NickName = develop.wAgentNickName;//(戶口別名)
      BossCName = develop.wMDBossCName;//boss名字
      BossNickName = develop.wMDBossNickName;//boss 別名
      AccountType = develop.wAccountType;//層級
      StayArea = develop.wStayArea;//常駐地區
      Language = develop.wLanguage;//語言
      FollowTeam = develop.wFollowTeam;//跟進組別
      FollowMember = develop.wFollowMember;//跟進成員
      PeriodInDays = develop.wActivePeriodInDays;//活躍週期
      CompCName = develop.wLatestCompCName;//場館
      InDateTime = develop.wLatestInDateTime;//最後入場時間

      if(BossCName && BossCName !== '') {
        isShowBoos = true;
        isShowBossStyle = 'develop_thead_left';
      }
    }

    const _showBossStyle = {
    };
    
    return (        
      <ListGroup>
        <ListGroupItem action>
          <Card>
            <CardHeader>
              <div className="rectangle row">                
                  <div className={`rectangle_thead ${ isShowBossStyle }`}>
                    <div>{Code_Display}</div>
                    { CName && NickName ? <div> | </div>: ''}
                    <div>{CName} { NickName ? <span>({NickName})</span>: ''} </div>
                  </div>
                {
                  isShowBoos &&
                  <div className="rectangle_thead_right develop_thead_right" >
                    <div className="rectangle_title">{Counterpart("Kpi.oldTent")}</div>
                    <div className="rectangle_name">{BossCName} {BossNickName ? <span>({BossNickName})</span> : ""}</div>
                  </div>
                }
              </div>
            </CardHeader>
            <CardBody>
              <div className="row newsfeed">
                <div className="col-sm-6 col-md-6 col-xs-6">
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.tier")}</dt>
                    <dd>{AccountType}</dd>
                  </dl>
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.permanentArea")}</dt>
                    <dd>{StayArea}</dd>
                  </dl>
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.language")}</dt>
                    <dd>{Language}</dd>
                  </dl>
                </div>
                <div className="col-sm-6 col-md-6 col-xs-6">
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.followGroup")}</dt>
                    <dd>{FollowTeam} | {FollowMember}</dd>
                  </dl>
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.activePeriod")}</dt>
                    <dd>{PeriodInDays}{Counterpart("Kpi.data")}</dd>
                  </dl>
                  <dl className="dl-horizontal">
                    <dt>{Counterpart("Kpi.lastentry")}</dt>
                    <dd>{CompCName} {InDateTime ? moment(InDateTime).format('YYYY-MM-DD') : '--'}</dd>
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

performance.propTypes = {    
    develop: PropTypes.object,
    modules: PropTypes.string
};
