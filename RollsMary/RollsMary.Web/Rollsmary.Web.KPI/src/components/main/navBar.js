import React, { Component } from "react";
import PropTypes from "prop-types";
import { Link } from "react-router-dom";
import { Pie } from 'react-chartjs-2';

import Counterpart from "counterpart";

export default class navBar extends Component { 
    constructor( props ) {
        super( props );
        this.toggle = this.toggle.bind(this);
        this.state= {
            isDisplayTable:false
        }
    }

    toggle (e) {
        e.preventDefault();
        this.props.toggle ();
    }
    render() {
        const {  summary, modules } = this.props; 

        let urlPath = '/performanceM';
        let moreWithCss = 'develop_data_right';
        let pieData = [];
        let pieColor = [];
        let itemDetails = [];
        if (summary && summary.length > 0) {
            if (modules === 'M' ) {
                itemDetails = summary[0].wCommM;
                urlPath = '/performanceM';
                pieData = summary[0].wCommM.map(u => u.wRate);
                pieColor = summary[0].wCommM.map(u => u.wColor);
            } else if (modules === 'develop' ) {
                itemDetails = summary[0].wActiveList;
                urlPath = '/develop';
                pieData = summary[0].wActiveList.map(u => u.wRate);
                pieColor = summary[0].wActiveList.map(u => u.wColor);
            } else if (modules === 'C') {
                itemDetails = summary[0].wCommByType;
                urlPath = '/performanceC';
                pieData = summary[0].wCommByType.map(u => u.wRate);
                pieColor = summary[0].wCommByType.map(u => u.wColor);
            } else if (modules === 'D') {
                itemDetails = summary[0].wCommByLocation;
                urlPath = '/performanceL';
                pieData = summary[0].wCommByLocation.map(u => u.wRate);
                pieColor = summary[0].wCommByLocation.map(u => u.wColor);
                moreWithCss = '';
            }
        }
        
        
        return (
            <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClass}`}><a onClick = {()=>this.toggle('M')}>{Counterpart("Kpi.Mscale")}</a></li>
        );
    }
}

navBar.propTypes = {    
    toggle: PropTypes.func.isRequired,
};

const mapStateToProps = ( state ) => {
    const { kpiStore } = state;
    return {
        langCd: authStore.langCd
    };
};

export default connect(
    mapStateToProps
)( navBar );