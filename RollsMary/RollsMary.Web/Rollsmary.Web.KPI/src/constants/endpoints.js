const Endpoints = {
    GetAgentSummary: 'GetAgentSummaryDetail'    
}

export function formatUrl( url, map ) {
    for (let key in map) {
        url = url.replace(':' + key, map[key]);
    }
    return url;
}

export default Endpoints;
