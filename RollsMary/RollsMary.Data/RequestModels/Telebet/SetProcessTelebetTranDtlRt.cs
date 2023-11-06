using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetTranDtlRt : BaseRt {
        [DataMember]
        public GetTelebetTranDtlResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }

        [DataMember]
        public long pSessionID { get; set; }

        [DataMember]
        public string pIsEastBetNewFlow { get; set; }
    }
}
