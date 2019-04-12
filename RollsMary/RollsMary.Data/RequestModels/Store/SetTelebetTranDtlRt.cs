using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SetTelebetTranDtlRt : BaseRt {
        [DataMember]
        public GetTelebetTranDtlResult pData { get; set; }

        [DataMember]
        public string pFunctionCD { get; set; }


        [DataMember]
        public string pIsEastBetNewFlow { get; set; }
    }
}