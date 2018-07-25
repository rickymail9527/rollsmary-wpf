import React, { Component } from "react";
import PropTypes from "prop-types";
import { connect } from "react-redux";
import Counterpart from "counterpart";

import RadarChart from "../../components/kpi/radarChart";
import PieChart from "../../components/kpi/pieChart";
import ReturnM from "../../components/kpi/returnM";
import { KpiServices } from '../../actions/kpiServices';

class kpi extends Component {
  constructor( props ) {
    super( props );

    this.kpiServices = new KpiServices();
    this.toggle = this.toggle.bind(this);

    this.state = {
      activeTab: 'M',
      activeClass: 'active',
    }
  }

  componentDidMount() {
    this.props.dispatch(
        this.kpiServices.getAgentSumary(
          this.props.usrId,
          this.props.yearMth
        )
    );
  }

  toggle(tab){
    this.setState({
      activeClass: '',
    });
    if (this.state.activeTab !== tab){
      this.setState({
        activeTab: tab,
      });
    }
  }

  render() {    
    return (
      <div>
        <div className="summary">          
          <RadarChart summary = {this.props.summary} />
        </div>
        <div style={{background:"rgba(231, 231, 231, 1)",padding: "7pt"}} >
          <div className="performance">
            <h3 className="performance_tit">{Counterpart("Kpi.performance")}</h3>
            <ul className="list-unstyled list-inline text-center sub-menu">
              <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClass}`}><a onClick = {()=>this.toggle('M')}>{Counterpart("Kpi.Mscale")}</a></li>
              <li className="col-sm-4 col-md-4 col-xs-4"><a onClick = {()=>this.toggle('C')}>{Counterpart("Kpi.fewClass")}</a></li>
              <li className="col-sm-4 col-md-4 col-xs-4"><a onClick = {()=>this.toggle('D')}>{Counterpart("Kpi.domain")}</a></li>
            </ul>
            <div className="performance develop">
              <PieChart summary = {this.props.summary} modules = {this.state.activeTab}/>
            </div>
          </div>

          <div className="performance summary_returnM">
            <h3 className="performance_tit">{Counterpart("Kpi.returnM")}</h3>
            <ReturnM summary = {this.props.summary} />
          </div>

          <div className="performance develop">
            <h3 className="performance_tit">{Counterpart("Kpi.developmentScale")}</h3>
            <PieChart summary = {this.props.summary} modules = "develop"/>
          </div>          
        </div>
      </div>
    );
  }
}
kpi.contextTypes = {
  store: PropTypes.object.isRequired,
  router: PropTypes.object.isRequired
};

function mapStateToProps(state) {
  const { kpiStore } = state;
  return {
      summary: kpiStore.data,
      usrId: kpiStore.usrId,
      yearMth: kpiStore.yearMth

  };
}

export default connect(
  mapStateToProps
)(kpi);