using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranCheckOutByAdmissionIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranCheckOutByAdmissionIDResult> wLst { get; set; }
    }
}