import React, { Component } from "react";
import PropTypes from "prop-types";
import { connect } from "react-redux";
import Counterpart from "counterpart";
import 'spinkit/css/spinkit.css';
import InfiniteScroll from 'react-infinite-scroll-component';
import { Input } from 'reactstrap';

import { DevelopServices } from '../../actions/developServices';
import DevelopEnt from "../../components/develop/developEnt";
import { Utils } from '../../utils/utils';


class develop extends Component {

  constructor( props ) {
    super( props );

    this.developServices = new DevelopServices();
    this.toggle = this.toggle.bind(this);
    this.loadDatas = this.loadDatas.bind(this);
    this.getData = this.getData.bind(this);
    this.pageSize = 10;

    this.state = {
      localDatas: [],
      startPage: 0,
      hasMoreItems: true,
      activeTab: 'I',
      activeClassI: 'active',
      activeClassN: '',
      activeClassL: '',
      searchKeyword: '',
    }
  }

  componentWillMount() {    
      this.getData();
  }

  componentWillReceiveProps( nextProps ){
    if(this.props.develops && !(this.props.develops.InLost_In || this.props.develops.InLost_NotIn || this.props.develops.InLost_Lost) &&
       nextProps.develops && (nextProps.develops.InLost_In || nextProps.develops.InLost_NotIn || nextProps.develops.InLost_Lost))
    {
      this.loadDatas(nextProps.develops);
    }
  }

  getData() {
    if (this.props.token && this.props.token !== '') {
      this.props.dispatch(
        this.developServices.getDevelopList(
          this.props.token,
          '',
          '',
          1,
          1000
        )
      );
    }
  }

  toggle(tab){
    if (tab === 'I') {
      this.setState({
        activeClassI: 'active',
        activeClassN: '',
        activeClassL: '',
        localDatas: [],
        startPage: 0,
        hasMoreItems: true,
      },() => {
        this.loadDatas(this.props.develops)
      });
    } else if (tab === 'N') {
      this.setState({
        activeClassI: '',
        activeClassN: 'active',
        activeClassL: '',
        localDatas: [],
        startPage: 0,
        hasMoreItems: true,
      },() => {
        this.loadDatas(this.props.develops)
      });
    } else if (tab === 'L') {
      this.setState({
        activeClassI: '',
        activeClassN: '',
        activeClassL: 'active',
        localDatas: [],
        startPage: 0,
        hasMoreItems: true,
      },() => {
        this.loadDatas(this.props.develops)
      });
    }
    if (this.state.activeTab !== tab){
      this.setState({
        activeTab: tab,
      },() => {
        this.loadDatas(this.props.develops)
      });
    }
  }

  serachWord(e) {
    const keyword = e.target.value;
    this.setState({
      searchKeyword: keyword,
      localDatas: [],
      startPage: 0,
      hasMoreItems: true,
    }, () => {
      this.loadDatas(this.props.develops)
    });
  }

  loadDatas( data ) {
    if( data && (data.InLost_In || data.InLost_NotIn || data.InLost_Lost)){      
      let _localDatas = [];
      let _sliceDatas = [];
      let _oldDatas = this.state.localDatas;
      let _page = this.state.startPage;
      let _hasMoreItems = true;
      let _search = this.state.searchKeyword.toLowerCase();

      if(this.state.activeTab === 'I' ) {
        _localDatas = data.InLost_In;
      } else if (this.state.activeTab === 'N'){
        _localDatas = data.InLost_NotIn;
      } else if (this.state.activeTab === 'L'){
        _localDatas = data.InLost_Lost;
      }

      if (_localDatas && _localDatas.length > 0 && _search !== '') {
        _localDatas = _localDatas.filter(p=>p.wAgentCode_Display.toLowerCase().indexOf(_search) >= 0 || 
                                Utils.JoinAgentCodeOld(p.wAgentCode_Display).toLowerCase().indexOf(_search) >= 0 ||
                                p.wAgentCName.toLowerCase().indexOf(_search) >= 0 || 
                                p.wAgentNickName.toLowerCase().indexOf(_search) >= 0);
      }

      if(_localDatas && _localDatas.length > 0 ) {
        let _endSize = (_page + 1) * this.pageSize;
        if (_endSize > _localDatas.length) _endSize = _localDatas.length;
        _sliceDatas = _localDatas.slice(_page * this.pageSize, _endSize);
      } else {
          _hasMoreItems = false;
      }
      
      if (_oldDatas && _oldDatas.length > 0 && _sliceDatas && _sliceDatas.length > 0) {
        _oldDatas.push(..._sliceDatas);
      } else {
        _oldDatas = _sliceDatas;
      }

      if(_oldDatas && _localDatas) {
        _hasMoreItems = _oldDatas.length < _localDatas.length;
        _page = _page + 1;
      }
      
      this.setState({
        startPage: _page,
        localDatas: _oldDatas,
        hasMoreItems: _hasMoreItems,
      });
    }
  }

  render() {
    let _data = this.state.localDatas;
    let _loadingText = 'Loading ...';
    let _dataLength = _data ? _data.length : 0;
    if (_dataLength === 0 ) _loadingText = 'no data';
    const loader = <div className="loader">{ _loadingText }</div>;
    const pullDownRefresh = <h3 style={{textAlign: 'center'}}>&#8595; {Counterpart("Kpi.refreshPulldown")}</h3>;
    const releaseRefresh = <h3 style={{textAlign: 'center'}}>&#8593; {Counterpart("Kpi.refreshRelease")}</h3>
    return (
      <div>
        <div className="search_fixed">
          <div className="search-bar-field">
            <Input type="text" id="name" placeholder={Counterpart("Kpi.search")} onChange={(e) => this.serachWord(e)} value = { this.state.searchKeyword } />
          </div>
          <ul className="list-unstyled list-inline text-center sub-menu">
            <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassI }`}><a onClick = {()=>this.toggle('I')}> {Counterpart("Kpi.monthEntry")} </a></li>
            <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassN }`}><a onClick = {()=>this.toggle('N')}> {Counterpart("Kpi.monthNullEntry")} </a></li>
            <li className={`col-sm-4 col-md-4 col-xs-4 ${ this.state.activeClassL }`}><a onClick = {()=>this.toggle('L')}> {Counterpart("Kpi.lapsed")} </a></li>
          </ul>
        </div>
        <InfiniteScroll
          dataLength={_dataLength}
          next={() => this.loadDatas(this.props.develops)}
          hasMore={this.state.hasMoreItems}
          loader={loader}
          pullDownToRefresh = {true}
          refreshFunction = {this.getData}
          pullDownToRefreshContent = {pullDownRefresh}
          releaseToRefreshContent = {releaseRefresh}
        >
          
          <div className="DevelopEnt_list">
          {
            _dataLength > 0 &&
            _data.map(( item, i) => (
            <DevelopEnt key = {i} develop = {item} />
            ))
          }         
          </div>
        </InfiniteScroll>
        {
          this.props.developLoading === true &&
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
      </div >
    );
  }
}

develop.contextTypes = {
  store: PropTypes.object.isRequired,
  router: PropTypes.object.isRequired
};

function mapStateToProps(state) {
  const { developStore, kpiStore } = state;
  return {
      develops: developStore.data,
      token: kpiStore.token,
      developLoading: developStore.loading,
  };
}

export default connect(
  mapStateToProps
)(develop);
