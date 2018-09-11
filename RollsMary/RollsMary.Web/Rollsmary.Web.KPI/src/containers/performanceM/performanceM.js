import React, { Component } from "react";
import Performance from "../../components/performanceM/performance";
import Counterpart from "counterpart";
import 'spinkit/css/spinkit.css';
import InfiniteScroll from 'react-infinite-scroll-component';
import { connect } from "react-redux";
import PropTypes from "prop-types";

import { KpiServices } from '../../actions/kpiServices';

class performanceM extends Component {
  constructor( props ) {
      super( props );

      this.kpiServices = new KpiServices();
      this.getData = this.getData.bind(this);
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

  render() {
    const { summary, KpiLoading } = this.props;
    const pullDownRefresh = <h3 style={{textAlign: 'center'}}>&#8595; {Counterpart("Kpi.refreshPulldown")}</h3>;
    const releaseRefresh = <h3 style={{textAlign: 'center'}}>&#8593; {Counterpart("Kpi.refreshRelease")}</h3>
    let itemDetails = [];

    let pathname = this.props.location.pathname;
    let modules = pathname.indexOf("performanceM") > -1 ? "M" :
                  pathname.indexOf("performanceC") > -1 ? "C" :
                  pathname.indexOf("performanceL") > -1 ? "L" : "M";

    if (summary && summary.length > 0) {
      if (modules === 'M'){
        itemDetails = summary[0].wCommM;
      } else if (modules === 'L'){
        itemDetails = summary[0].wCommByLocation;
      } else if (modules === 'C'){
        itemDetails = summary[0].wCommByType;
      }
    }
    
    return (
      <div style={{height:'100%',background:'#e6e6e6'}}>
        <InfiniteScroll          
            hasMore={false}          
            pullDownToRefresh = {true}
            refreshFunction = {this.getData}
            pullDownToRefreshContent = {pullDownRefresh}
            releaseToRefreshContent = {releaseRefresh}
        >        
          <div className="Performance_M">
          {
            itemDetails.map(( items, i ) => (
            <Performance key = { i } items = { items } />
            ))
          }
          </div>        
        </InfiniteScroll>
        {
          KpiLoading === true &&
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

performanceM.contextTypes = {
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
)(performanceM);
