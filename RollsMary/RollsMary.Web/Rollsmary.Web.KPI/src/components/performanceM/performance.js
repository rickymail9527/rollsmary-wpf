import React, { Component } from "react";
import PropTypes from "prop-types";
import Counterpart from "counterpart";

export default class performance extends Component {
    constructor( props ) {
        super( props );
    }     
    render() {
        const { items } = this.props;
        return (                             
            <div className="performance summary_returnM">
                <div className="performance_data row summary_returnM_data">
                <div className="col-sm-1 col-md-1 col-xs-1 Performance_M_data_bg" style={{background:items.wColor}}></div>
                    <div className="col-sm-11 col-md-11 col-xs-11 performance_data_right">
                        <p style={{color:items.wColor}}><i>{`${ items.wHeader } ${ items.wRate }%`} </i><span>{ items.wCommAmt }萬</span></p>
                        <p><i>{Counterpart("Kpi.upNumber")}</i><span>{ items.wCommWinAmt }萬</span></p>
                        <p><i>{Counterpart("Kpi.downNumber")}</i><span>{ items.wCommLossAmt }萬</span></p>
                    </div>
                </div>
            </div>
        );
    }
}

performance.propTypes = {    
    items: PropTypes.array,
};
