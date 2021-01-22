using RollsMary.Data.DataContext.EMIDataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetCapitalTran_Store_RefNoRp : BaseListRp {

        [DataMember]
        public GetCapitalTran_Store_RefNoResult wLst { get; set; }
    }
}