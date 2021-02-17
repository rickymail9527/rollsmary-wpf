using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetAppSIPTelInfoBySIPNumberRp : BaseListRp {
        [DataMember]
        public List<GetAppSIPTelInfoBySIPNumberResult> wLst { get; set; }
    }
}