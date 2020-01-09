const Endpoints = {
    GetAgentSummary: 'GetAgentSummaryDetail',
    GetAgentInLost: 'GetAgentInLost',
    GetToken: 'GenToken',
    GetAgentMarker: 'GetAgentMarker'
}

export function formatUrl( url, map ) {
    for (let key in map) {
        url = url.replace(':' + key, map[key]);
    }
    return url;
}

export default Endpoints;
