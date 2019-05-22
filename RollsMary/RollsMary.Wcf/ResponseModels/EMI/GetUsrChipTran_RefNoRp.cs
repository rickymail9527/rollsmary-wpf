using RollsMary.Data.DataContext.EMIDataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetUsrChipTran_RefNoRp : BaseListRp {

        [DataMember]
        public GetUsrChipTran_RefNoResult wLst { get; set; }
    }
}