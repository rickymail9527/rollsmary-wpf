import React, { Component } from "react";
import PropTypes from "prop-types";
import { Link } from "react-router-dom";
import { Pie } from 'react-chartjs-2';
import {Utils} from "../../utils/utils";

import Counterpart from "counterpart";

export default class pieChart extends Component {        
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
        
        const pie = {
            datasets: [
              {
                data: pieData,
                backgroundColor: pieColor,
                hoverBackgroundColor: pieColor,
              }],
          };
      
        const pieOptions = {      
            // hide dataset labels -- "My first radar"
            legend: {
                display:false
            },
            layout: {
                padding: {
                left: 0,
                right: 0,
                top: 15,
                bottom: 15
                }
            },
            tooltips: {
                enabled: false
            }
        };
        return (
            <div className="performance_data row develop_data">
                <div className="col-sm-4 col-md-4 col-xs-4 performance_data_left">
                    <Pie width={'100%'} height={'100%'} data={pie} options = {pieOptions}/>
                </div>
                <div className={`col-sm-7 col-md-7 col-xs-7 performance_data_right ${ moreWithCss }`}>
                {
                    itemDetails.map(( items, i ) => (                        
                    <p key = {i} ><b style={{background: items.wColor}}></b><i>{`${ items.wHeader } ${ items.wRate }%`}</i><span>{ Utils.HKDnumber(items.wCommAmt) }{ modules === 'develop' ? Counterpart("Kpi.permanent") : Counterpart("Kpi.thousand") }</span></p>
                    ))
                }                    
                </div>
                <div className="col-sm-1 col-md-1 col-xs-1">
                    <Link to = { urlPath }><i className="fa fa-angle-right fa-lg"></i> </Link>
                </div>
            </div>
        );
    }
}

pieChart.propTypes = {    
    summary: PropTypes.array,
    modules: PropTypes.string
};
