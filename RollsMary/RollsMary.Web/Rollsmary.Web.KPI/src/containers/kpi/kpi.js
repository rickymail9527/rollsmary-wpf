import React, { Component } from "react";
import PropTypes from "prop-types";
import { connect } from "react-redux";
import Counterpart from "counterpart";
import 'spinkit/css/spinkit.css';
import InfiniteScroll from 'react-infinite-scroll-component';

import RadarChart from "../../components/kpi/radarChart";
import PieChart from "../../components/kpi/pieChart";
import ReturnM from "../../components/kpi/returnM";
import { KpiServices } from '../../actions/kpiServices';

class kpi extends Component {
  constructor( props ) {
    super( props );

    this.kpiServices = new KpiServices();
    this.toggle = this.toggle.bind(this);
    this.getData = this.getData.bind(this);

    this.state = {
      activeTab: 'M',
      activeClassM: 'active',
      activeClassC: '',
      activeClassD: '',
    }
  }

  componentWillMount() {
    this.getData();
  }

  getData() {
    if (this.props.token && this.props.token !== '') {
      this.props.dispatch(
          this.kpiServices.getAgentSumary(
            this.props.token
          )
      );
    }
  }

  toggle(tab){
    if (tab === 'M') {
      this.setState({
        activeClassM: 'active',
        activeClassC: '',
        activeClassD: '',
      });
    } else if (tab === 'C') {
      this.setState({
        activeClassM: '',
        activeClassC: 'active',
        activeClassD: '',
      });
    } else if (tab === 'D') {
      this.setState({
        activeClassM: '',
        activeClassC: '',
        activeClassD: 'active',
      });
    }
    if (this.state.activeTab !== tab){
      this.setState({
        activeTab: tab,
      });
    }
  }

  render() {    
    const pullDownRefresh = <h3 style={{textAlign: 'center'}}>&#8595; {Counterpart("Kpi.refreshPulldown")}</h3>;
    const releaseRefresh = <h3 style={{textAlign: 'center'}}>&#8593; {Counterpart("Kpi.refreshRelease")}</h3>
    return (
      <div>
        <InfiniteScroll          
          hasMore={false}          
          pullDownToRefresh = {true}
          refreshFunction = {this.getData}
          pullDownToRefreshContent = {pullDownRefresh}
          releaseToRefreshContent = {releaseRefresh}
        >
        <div className="summary">          
          <RadarChart summary = {this.props.summary} />
        </div>
        <div style={{background:"rgba(231, 231, 231, 1)",padding: "7pt"}} >
          <div className="performance">
            <h3 className="performance_tit">{Counterpart("Kpi.performance")}</h3>
            <ul className="list-unstyled list-inline text-center sub-menu">
              <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassM}`}><a onClick = {()=>this.toggle('M')}>{Counterpart("Kpi.Mscale")}</a></li>
              <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassC}`}><a onClick = {()=>this.toggle('C')}>{Counterpart("Kpi.fewClass")}</a></li>
              <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassD}`}><a onClick = {()=>this.toggle('D')}>{Counterpart("Kpi.domain")}</a></li>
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
        </InfiniteScroll>

        {
          this.props.KpiLoading === true &&
          <div className="kip-loading" style={{height: document.body.scrollHeight > 1200 ? 1200 : document.body.scrollHeight }}>
            <div className="sk-circle sk-circle">
              <div className="sk-circle1 sk-child"></div>
              <div className="sk-circle2 sk-child"></div>
              <div className="sk-circle3 sk-child"></div>
              <div className="sk-circle4 sk-child"></div>
              <div className="sk-circle5 sk-child"></div>
              <div className="sk-circle6 sk-child"></div>
              <div className="sk-circle7 sk-child"></div>
              <div className="sk-circle8 sk-child"></div>
              <div className="sk-circle9 sk-child"></div>
              <div className="sk-circle10 sk-child"></div>
              <div className="sk-circle11 sk-child"></div>
              <div className="sk-circle12 sk-child"></div>
            </div> 
          </div>
        }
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
      token: kpiStore.token,
      KpiLoading: kpiStore.loading
  };
}

export default connect(
  mapStateToProps
)(kpi);