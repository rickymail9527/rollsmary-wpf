import React, { Component } from "react";
import PropTypes from "prop-types";
import { Radar } from 'react-chartjs-2';
import Counterpart from "counterpart";
import { Progress } from 'reactstrap';

export default class radarChart extends Component {
    constructor( props ) {
        super( props );
    }     
    render() {
        const {  summary } = this.props; 
        let totalCommRate = 0;
        let totalSettleMRate = 0;
        let totalActiveRate = 0;
        let totalCommAmt = 0;

        console.log('****************');
        console.log(summary);
        let radarData = new Array();
        
        if (summary && summary.length > 0) {
            totalCommRate = summary[0].wTotalCommAmtRate;
            totalSettleMRate = summary[0].wTotalSettleMRate;
            totalActiveRate = summary[0].wTotalActiveRate;
            totalCommAmt = String(summary[0].wTotalCommAmt).replace(/(\d{4})/g,'$1,');            
            radarData.push(totalCommRate);
            radarData.push(totalSettleMRate);
            radarData.push(totalActiveRate);
        }
        console.log('*********radar data*******');
        console.log(radarData);
        const radar = {  
            labels: [Counterpart("Kpi.performance"), Counterpart("Kpi.returnM"), Counterpart("Kpi.development")],
            datasets: [
              {
                labels: 'My first radar',
                backgroundColor: 'rgba(52,123,204,0.2)',
                borderColor: 'rgba(52,123,204,1)',
                pointBackgroundColor: 'rgba(52,123,204,1)',
                pointBorderColor: '#fff',
                pointHoverBackgroundColor: '#fff',
                pointHoverBorderColor: 'rgba(52,123,204,1)',
                data: radarData
              }
            ]
        };
      
        const radarOptions = {
            scale: {
                //display:false,
                // radar 為圓形
                gridLines: {        
                    circular: true
                },
                // 比例 setting
                ticks: {
                    beginAtZero: true,
                    max: 100,
                    min: 0,
                    stepSize:20,
                    display: false
                },
                pointLabels: {
                    fontSize: 14,
                    fontColor: 'rgb(52,123,204)'
                }
            },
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
            }
        };

        return (
            <div className="summary_trend row">
              <div className="summary_trend_left chart-wrapper col-sm-8 col-md-8 col-xs-8">
                <Radar data={radar} options = {radarOptions} width="100%" height="100%" />
              </div>
              <div className="summary_trend_right col-sm-4 col-md-4 col-xs-4">
                <ul>
                  <li>
                    <p>{Counterpart("Kpi.performance")}</p>
                    <p>{ totalCommAmt }</p>
                    <span><Progress value={ totalCommRate } className="mb-3" /></span>
                  </li>
                  <li>
                    <p>{Counterpart("Kpi.returnM")}</p>
                    <p>{`${totalSettleMRate}%`}</p>
                    <span><Progress value={ totalSettleMRate } className="mb-3" /></span>
                  </li>
                  <li>
                    <p>{Counterpart("Kpi.developmentScale")}</p>
                    <p className="red">{`${totalActiveRate}%`}</p>
                    <span><Progress value={ totalActiveRate } className="mb-3" color="danger"  /></span>
                  </li>
                </ul>
              </div>
          </div>            
        );
    }
}

radarChart.propTypes = {    
    summary: PropTypes.array
};