import React, { Component } from "react";
import PropTypes from "prop-types";
import { Redirect } from "react-router-dom";
import Counterpart from "counterpart";

export default class radarChart extends Component {
    constructor( props ) {
        super( props );

        this.state = {
            redirectToReferrer: false,
            redirectFrom: '/kpi',
            redirectTo: '/',
        }
    }

    redirectTo( item ) {
        this.setState({
            redirectToReferrer: true,
            redirectTo: item,
        });
    }

    render() {
        const { summary } = this.props; 
        let settleMRate = 0;
        let markAmt = 0;
        let settleMarkAmt = 0;

        console.log('****************');
        console.log(summary);        
        if (summary && summary.length > 0) {
            settleMRate = summary[0].wTotalSettleMRate;
            markAmt = String(summary[0].wMarkerAmt).replace(/(\d{4})/g,'$1,');
            settleMarkAmt = String(summary[0].wSettleMarkerAmt).replace(/(\d{4})/g,'$1,');
        }

        if (this.state.redirectToReferrer) {
            return (
                <Redirect from={this.state.redirectFrom} to ={ this.state.redirectTo} />
            )
        }
        return (
            <div className="performance_data row summary_returnM_data">
                <div className="col-sm-1 col-md-1 col-xs-1"></div>
                <div className="col-sm-10 col-md-10 col-xs-10 performance_data_right">
                    <p><i>{Counterpart("Kpi.monthComeM")}</i><span>{ markAmt }萬</span></p>
                    <p><i>{Counterpart("Kpi.monthReturnM")}</i><span>{ settleMarkAmt }萬</span></p>
                    <p><i>{Counterpart("Kpi.ratioReturnM")}</i><span>{ settleMRate }%</span></p>
                </div>
                <div className="col-sm-1 col-md-1 col-xs-1">
                    <a onClick = {() => this.redirectTo("./returnM") }><i className="fa fa-angle-right fa-lg"></i></a>
                </div>
            </div>
        );
    }
}

radarChart.propTypes = {    
    summary: PropTypes.array
};
