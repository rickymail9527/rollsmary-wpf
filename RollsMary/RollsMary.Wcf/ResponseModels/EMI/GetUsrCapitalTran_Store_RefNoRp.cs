using RollsMary.Data.DataContext.EMIDataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetUsrCapitalTran_Store_RefNoRp : BaseListRp {

        [DataMember]
        public GetUsrCapitalTran_Store_RefNoResult wLst { get; set; }
    }
}