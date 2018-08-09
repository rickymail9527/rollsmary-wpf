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


export default class develop extends Component {
  render() {
    return (          
      <div>
        <div className="search-bar-field">
          <Input type="text" id="name" placeholder={Counterpart("Kpi.search")} required />
        </div>

        <ul className="list-unstyled list-inline text-center sub-menu">
          <li className="col-sm-4 col-md-4 col-xs-4 active"><a href=""> 本月入場 </a></li>
          <li className="col-sm-4 col-md-4 col-xs-4"><a href="">本月無入場</a></li>
          <li className="col-sm-4 col-md-4 col-xs-4"><a href="">流失</a></li>
        </ul>

        <ListGroup>
          <ListGroupItem action>
            <Card>
              <CardHeader>
                <div className="rectangle">
                  <div className="rectangle_thead">
                    <div>(AA)001組 9999</div>
                    <div> | </div>
                    <div>陳小吉 (陳總)</div>
                  </div>
                  <div className="rectangle_thead_right" >
                    <div className="rectangle_title">幕老</div>
                    <div className="rectangle_name">李民旻 (民哥)</div>
                  </div>
                </div>
              </CardHeader>
              <CardBody>
                <div className="row newsfeed">
                  <div className="col-sm-6 col-md-6 col-xs-6">
                    <dl className="dl-horizontal">
                      <dt>層級</dt>
                      <dd>金太陽</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>常住地區</dt>
                      <dd>香港</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>語言</dt>
                      <dd>廣東話</dd>
                    </dl>
                  </div>
                  <div className="col-sm-6 col-md-6 col-xs-6">
                    <dl className="dl-horizontal">
                      <dt>跟進組別</dt>
                      <dd>A-team | Brian</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>活躍週期</dt>
                      <dd>60天</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>最後入場</dt>
                      <dd>星際 2018-06-21</dd>
                    </dl>
                  </div>
                </div>
              </CardBody>
            </Card>
          </ListGroupItem>
          <ListGroupItem action>
            <Card>
              <CardHeader>
                <div className="rectangle">
                  <div className="rectangle_thead">
                    <div>(AA)001組 9999</div>
                    <div> | </div>
                    <div>陳小吉 (陳總)</div>
                  </div>
                  <div className="rectangle_thead_right" >
                    <div className="rectangle_title">幕老</div>
                    <div className="rectangle_name">李民旻 (民哥)</div>
                  </div>
                </div>
              </CardHeader>
              <CardBody>
                <div className="row newsfeed">
                  <div className="col-sm-6 col-md-6 col-xs-6">
                    <dl className="dl-horizontal">
                      <dt>層級</dt>
                      <dd>金太陽</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>常住地區</dt>
                      <dd>香港</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>語言</dt>
                      <dd>廣東話</dd>
                    </dl>
                  </div>
                  <div className="col-sm-6 col-md-6 col-xs-6">
                    <dl className="dl-horizontal">
                      <dt>跟進組別</dt>
                      <dd>A-team | Brian</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>活躍週期</dt>
                      <dd>60天</dd>
                    </dl>
                    <dl className="dl-horizontal">
                      <dt>最後入場</dt>
                      <dd>星際 2018-06-21</dd>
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
