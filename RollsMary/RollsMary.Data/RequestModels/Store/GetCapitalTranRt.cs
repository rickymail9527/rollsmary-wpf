using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetCapitalTranRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
        
        [DataMember]
        public string pCurrCode { get; set; }

        //-- 下線 OR 指定AGENT
        [DataMember]
        public Char pSubsidiary { get; set; }
        
        
    }
}