import React, { Component } from "react";
import { Nav, NavItem } from 'reactstrap';
import { Link } from "react-router-dom";
import PropTypes from "prop-types";
import Counterpart from "counterpart";
import "./header.css";
// import icon_back from "material-ui/image/navigate_before";
//import RaisedButton from 'material-ui/RaisedButton';

export default class Header extends Component {    
    render() {
      let pathname = this.props.location.pathname;
      let isKpiPage = pathname.indexOf("kpi") < 0 ;
      let titleKet = pathname.indexOf("kpi") > -1 ? "kpi" : 
                    pathname.indexOf("develop") > -1 ? "developmentScale" : 
                    pathname.indexOf("returnM") > -1 ? "returnM" :
                    pathname.indexOf("performanceM") > -1 ? "titlePerM" :
                    pathname.indexOf("PerformancArea") > -1 ? "titlePerArea" : "kpi";

      return (
        <React.Fragment>
          { isKpiPage &&
            <Nav navbar>
              <NavItem className="px-2 ">
                <Link to="/kpi" className = "nav-link">
                  <i className="fa fa-angle-left fa-lg"></i><span className = "kpi-header-nav-back"> {Counterpart("Kpi.kpi")} </span>
                </Link>
              </NavItem>
            </Nav>
          }
          <div className="kpi-header-title">{Counterpart(`Kpi.${titleKet}`)}</div>
        </React.Fragment>        
      );
    }
}

Header.propTypes = {
    location: PropTypes.object,
};
