using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetCurrencyRateRt : BaseRt {

        [DataMember]
        public GetCurrencyRateResult pData { get; set; }
    }
}