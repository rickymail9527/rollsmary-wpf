export default function convertSCToken(sctoken) {
    var json = JSON.parse(sctoken)


    
    var jsonstr = JSON.stringify({
        requestId : json.requestId
        ,sys_source : json.ss
        ,sys_source_theme : json.sst
        ,sys_function : json.sf
        ,agentcodein : json.agent
        ,verify_digits : json.vd
        ,dial_code : json.dc
        ,phone_no : json.phn
        ,curr_code : json.curr
        ,amount : json.amt
    })
    return jsonstr
      
}