using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetShiftAuth_RowIDRp : BaseListRp {

        [DataMember]
        public GetShiftAuth_RowIDResult wLst { get; set; }
    }
}