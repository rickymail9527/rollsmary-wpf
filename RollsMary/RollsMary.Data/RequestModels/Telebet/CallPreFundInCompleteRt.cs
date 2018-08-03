using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallPreFundInCompleteRt : BaseRt {
        [DataMember]
        public GetTelebetTranInfoResult pData { get; set; }

        [DataMember]
        public long pTelebetTranDtlRid { get; set; }

        [DataMember]
        public string pIsEastBetNewFlow { get; set; }

    }
}
