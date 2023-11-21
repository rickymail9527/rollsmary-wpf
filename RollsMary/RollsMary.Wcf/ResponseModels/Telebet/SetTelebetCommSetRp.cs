using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;


namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class SetTelebetCommSetRp : BaseListRp {

        [DataMember]
        public List<SetTelebetCommSetResult> wLst { get; set; }
    }
}
