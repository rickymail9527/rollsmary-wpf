using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetShiftUser_RowIDRp : BaseListRp {

        [DataMember]
        public GetShiftUser_RowIDResult wLst { get; set; }
    }
}