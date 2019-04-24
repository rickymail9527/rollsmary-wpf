var apiBaseUri = window.baseURL; //process.env.REACT_APP_API_BASE_URL || 'http://RollsMary.WebAPI.SUN/ApiSUNMDKPI/V1/'

var config = {
    APP_VERSION: '0.10720',
    API_BASE_URL: apiBaseUri,
    DEFAULT_PAGE_SIZE: 20
};


export var MergeIn = function(cfg){
  Object.assign(config, cfg)
}

export var Config = config
