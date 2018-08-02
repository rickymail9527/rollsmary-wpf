import React, { Component } from "react";
import Counterpart from "counterpart";
import { Input, 
         ListGroup, 
         ListGroupItem, 
         ListGroupItemHeading, 
         ListGroupItemText, 
         Card, 
         CardBody, 
         CardHeader 
        } from 'reactstrap';


export default class ReturnM extends Component {
  render() {
    return (          
      <div>
        <div className="search-bar-field">
          <Input type="text" id="name" placeholder={Counterpart("Kpi.search")} required />
        </div>

        <ul className="list-unstyled list-inline text-center sub-menu">
          <li className="col-sm-4 col-md-4 col-xs-4 active"><a href="">{Counterpart("Kpi.monthComeM")}</a></li>
          <li className="col-sm-4 col-md-4 col-xs-4"><a href="">{Counterpart("Kpi.monthReturnM")}</a></li>
          <li className="col-sm-4 col-md-4 col-xs-4"><a href="">{Counterpart("Kpi.all")}</a></li>
        </ul>

        <ListGroup>
          <ListGroupItem action>
            <Card>
              <CardHeader className="returnM_heard">
                <div className="rectangle rectangle_n_bg row">
                  <div className="rectangle_thead col-sm-8 col-md-8 col-xs-8">
                    <div>(AA)001組 9999</div>
                    <div> | </div>
                    <div>陳小吉 (陳總)</div>
                    <div> | </div>
                    <div>M0001</div>
                  </div>
                  <div className="rectangle_thead_right col-sm-4 col-md-4 col-xs-4 " >
                        <div className="unfinished">{Counterpart("Kpi.unfinished")}</div>
                    </div>
                </div>
              </CardHeader>
              <CardBody className="returnM_list">
                <div className="home_m">
                    <div>
                        <dl className="row">
                            <dt className=" col-sm-6 col-md-6 col-xs-6 lending">{Counterpart("Kpi.lending")} 1,000萬 {Counterpart("Kpi.HKD")}</dt>
                            <dd className=" col-sm-6 col-md-6 col-xs-6 balance">{Counterpart("Kpi.remainingSum")} 320萬</dd>
                        </dl>
                        <dl className="row lending_data">
                            <dt className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.dateBorrowing")}2018-03-21 12:00</dt>
                            <dd className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.lastCountDate")}2018-04-21 12:00</dd>
                        </dl>
                    </div>
                </div>
              </CardBody>
            </Card>
          </ListGroupItem>
        </ListGroup>

        <ListGroup>
          <ListGroupItem action>
            <Card>
              <CardHeader className="returnM_heard">
                <div className="rectangle rectangle_n_bg row">
                  <div className="rectangle_thead col-sm-8 col-md-8 col-xs-8">
                    <div>(AA)001組 9999</div>
                    <div> | </div>
                    <div>陳小吉 (陳總)</div>
                    <div> | </div>
                    <div>M0001</div>
                  </div>
                  <div className="rectangle_thead_right col-sm-4 col-md-4 col-xs-4 " >
                        <div className="finished">{Counterpart("Kpi.finished")}</div>
                    </div>
                </div>
              </CardHeader>
              <CardBody className="returnM_list">
                <div className="home_m">
                    <div>
                        <dl className="row">
                            <dt className=" col-sm-6 col-md-6 col-xs-6 lending">{Counterpart("Kpi.lending")} 1,000萬 {Counterpart("Kpi.HKD")}</dt>
                            <dd className=" col-sm-6 col-md-6 col-xs-6 balance_null">{Counterpart("Kpi.remainingSum")} 320萬</dd>
                        </dl>
                        <dl className="row lending_data">
                            <dt className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.dateBorrowing")}2018-03-21 12:00</dt>
                            <dd className="col-sm-6 col-md-6 col-xs-6">{Counterpart("Kpi.lastCountDate")}2018-04-21 12:00</dd>
                        </dl>
                    </div>
                </div>
              </CardBody>
            </Card>
          </ListGroupItem>
        </ListGroup>
      </div >
    );
    }
}
