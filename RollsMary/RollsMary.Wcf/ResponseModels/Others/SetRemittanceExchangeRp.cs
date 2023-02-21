using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class SetRemittanceExchangeRp : BaseListRp {
        [DataMember]
        public List<SetRemittanceExchangeResult> wLst { get; set; }
    }
}