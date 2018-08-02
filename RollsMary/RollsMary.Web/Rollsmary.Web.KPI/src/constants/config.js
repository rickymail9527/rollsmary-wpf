var apiBaseUri = process.env.API_BASE_URL || 'http://192.168.240.21:1270/RollsMary.WebAPI.SUN/ApiSUNMDKPI/V1/'

var config = {
    APP_VERSION: '0.10720',
    API_BASE_URL: apiBaseUri,
    DEFAULT_PAGE_SIZE: 20
};


export var MergeIn = function(cfg){
  Object.assign(config, cfg)
}

export var Config = config
