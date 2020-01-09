import React, { Component } from "react";
import PropTypes from "prop-types";
import { Link } from "react-router-dom";
import Counterpart from "counterpart";
import { Utils } from '../../utils/utils';

export default class radarChart extends Component {
    render() {
        const { summary } = this.props; 
        let settleMRate = 0;
        let markAmt = 0;
        let settleMarkAmt = 0;
      
        if (summary && summary.length > 0) {
            settleMRate = summary[0].wTotalSettleMRate;
            markAmt = Utils.HKDnumber(summary[0].wMarkerAmt);
            settleMarkAmt = Utils.HKDnumber(summary[0].wSettleMarkerAmt);
        }
        
        return (
            <div className="performance_data row summary_returnM_data">
                <div className="col-sm-1 col-md-1 col-xs-1"></div>
                <div className="col-sm-10 col-md-10 col-xs-10 performance_data_right">
                    <p><i>{Counterpart("Kpi.monthComeM")}</i><span>{ markAmt }{Counterpart("Kpi.thousand")}</span></p>
                    <p><i>{Counterpart("Kpi.monthReturnM")}</i><span>{ settleMarkAmt }{Counterpart("Kpi.thousand")}</span></p>
                    <p><i>{Counterpart("Kpi.ratioReturnM")}</i><span>{ settleMRate }%</span></p>
                </div>
                <div className="col-sm-1 col-md-1 col-xs-1">
                    <Link to = "/returnM" ><i className="fa fa-angle-right fa-lg"></i></Link>
                </div>
            </div>
        );
    }
}

radarChart.propTypes = {    
    summary: PropTypes.array
};
