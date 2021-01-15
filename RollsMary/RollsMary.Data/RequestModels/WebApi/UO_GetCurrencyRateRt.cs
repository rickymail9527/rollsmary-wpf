using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_GetCurrencyRateRt : BaseListRt {
        [DataMember]
        public string currency_code_from { get; set; }
    }
}