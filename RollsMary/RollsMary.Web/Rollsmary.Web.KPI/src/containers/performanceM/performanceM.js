import React, { Component } from "react";
import Performance from "../../components/performanceM/performance";
import { KpiServices } from '../../actions/kpiServices';
import { connect } from "react-redux";
import PropTypes from "prop-types";

class performanceM extends Component {
  constructor( props ) {
      super( props );
  }

  render() {
    const { summary } = this.props;
    let itemDetails = new Array();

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
        <div className="Performance_M">
        {
          itemDetails.map(( items, i ) => (
          <Performance key = { i } items = { items } />
          ))
        }
        </div>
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
      usrId: kpiStore.usrId,
      yearMth: kpiStore.yearMth

  };
}

export default connect(
  mapStateToProps
)(performanceM);
