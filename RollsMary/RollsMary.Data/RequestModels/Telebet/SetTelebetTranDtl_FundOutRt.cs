using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetTranDtl_FundOutRt : BaseRt {
        [DataMember]
        public GetTelebetTranDtl_ByGuidResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }

        [DataMember]
        public long pSessionID { get; set; }
    }
}
