import React, { Component } from "react";
import { Bar, Doughnut, Line, Pie, Polar, Radar } from 'react-chartjs-2';
import Counterpart from "counterpart";
import { Input, 
         ListGroup, 
         ListGroupItem, 
         ListGroupItemHeading, 
         ListGroupItemText, 
         Card, 
         CardBody, 
         CardHeader,
         Progress,
         CardColumns
        } from 'reactstrap';

export default class Summary extends Component {
  render() {
    const radar = {  
      labels: [Counterpart("Kpi.performance"), Counterpart("Kpi.returnM"), Counterpart("Kpi.developmentScale")],
      datasets: [
        {
          labels: 'My first radar',
          backgroundColor: 'rgba(52,123,204,0.2)',
          borderColor: 'rgba(52,123,204,1)',
          pointBackgroundColor: 'rgba(52,123,204,1)',
          pointBorderColor: '#fff',
          pointHoverBackgroundColor: '#fff',
          pointHoverBorderColor: 'rgba(52,123,204,1)',
          data: [65, 59, 90],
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

    const pie = {
      labels: [
        'Red',
        'Green',
        'Yellow',
      ],
      datasets: [
        {
          data: [300, 50, 100],
          backgroundColor: [
            '#FF6384',
            '#36A2EB',
            '#FFCE56',
          ],
          hoverBackgroundColor: [
            '#FF6384',
            '#36A2EB',
            '#FFCE56',
          ],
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
      }
    };
    return (          
      <div>
        <div className="summary">
          <div className="summary_trend row">
              <div className="summary_trend_left chart-wrapper col-sm-8 col-md-8 col-xs-8">
                <Radar width="100%" height="100%" data={radar} options = {radarOptions} />
              </div>
              <div className="summary_trend_right col-sm-4 col-md-4 col-xs-4">
                <ul>
                  <li>
                    <p>{Counterpart("Kpi.performance")}</p>
                    <p>28,200</p>
                    <span><Progress value={2 * 5} className="mb-3" /></span>
                  </li>
                  <li>
                    <p>{Counterpart("Kpi.returnM")}</p>
                    <p>70%</p>
                    <span><Progress value={4 * 5} className="mb-3" /></span>
                  </li>
                  <li>
                    <p>{Counterpart("Kpi.developmentScale")}</p>
                    <p className="red">50%</p>
                    <span><Progress value={6 * 5} className="mb-3" color="danger"  /></span>
                  </li>
                </ul>
              </div>
          </div>
        </div>

        <div style={{background:"rgba(231, 231, 231, 1)",padding: "7pt"}} >
          <div className="performance">
            <h3 className="performance_tit">{Counterpart("Kpi.performance")}</h3>
            <ul className="list-unstyled list-inline text-center sub-menu">
              <li className="col-sm-4 col-md-4 col-xs-4 active"><a href="">{Counterpart("Kpi.Mscale")}</a></li>
              <li className="col-sm-4 col-md-4 col-xs-4"><a href="">{Counterpart("Kpi.fewClass")}</a></li>
              <li className="col-sm-4 col-md-4 col-xs-4"><a href="">{Counterpart("Kpi.domain")}</a></li>
            </ul>
            <div className="performance develop">
              <div className="performance_data row develop_data">
                  <div className="col-sm-4 col-md-4 col-xs-4 performance_data_left">
                    <Pie width={'100%'} height={'100%'} data={pie} options = {pieOptions}/>
                  </div>
                  <div className="col-sm-7 col-md-7 col-xs-7 performance_data_right develop_data_right">
                      <p><b></b><i>{Counterpart("Kpi.mNumber")} 60%</i><span>11,280萬</span></p>
                      <p><b></b><i>{Counterpart("Kpi.cash")} 10%</i><span>11,280萬</span></p>
                  </div>
                  <div className="col-sm-1 col-md-1 col-xs-1">
                    <i className="fa fa-angle-right fa-lg"></i>
                  </div>
              </div>
            </div>
          </div>

          <div className="performance summary_returnM">
            <h3 className="performance_tit">{Counterpart("Kpi.returnM")}</h3>
            <div className="performance_data row summary_returnM_data">
                <div className=""></div>
                <div className="col-sm-10 col-md-10 col-xs-10 performance_data_right">
                    <p><i>{Counterpart("Kpi.monthComeM")}</i><span>16,920萬</span></p>
                    <p><i>{Counterpart("Kpi.monthReturnM")}</i><span>8,000萬</span></p>
                    <p><i>{Counterpart("Kpi.ratioReturnM")}</i><span>92%</span></p>
                </div>
                <div className="col-sm-1 col-md-1 col-xs-1">
                  <i className="fa fa-angle-right fa-lg"></i>
                </div>
            </div>
          </div>

          <div className="performance develop">
            <h3 className="performance_tit">{Counterpart("Kpi.developmentScale")}</h3>
            <div className="performance_data row develop_data">
                <div className="col-sm-4 col-md-4 col-xs-4 performance_data_left">
                  <Pie width={'100%'} height={'100%'} data={pie} options = {pieOptions}/>
                </div>
                <div className="col-sm-7 col-md-7 col-xs-7 performance_data_right develop_data_right">
                    <p><b></b><i>{Counterpart("Kpi.ratioWorking")} 60%</i><span>60戶口</span></p>
                    <p><b></b><i>{Counterpart("Kpi.ratioRunOff")} 10%</i><span>10戶口</span></p>
                </div>
                <div className="col-sm-1 col-md-1 col-xs-1">
                  <i className="fa fa-angle-right fa-lg"></i>
                </div>
            </div>
          </div>
          
        </div>
      </div>
    );
    }
}
