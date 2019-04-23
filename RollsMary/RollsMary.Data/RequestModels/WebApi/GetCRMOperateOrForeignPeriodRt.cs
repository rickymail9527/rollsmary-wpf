using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMOperateOrForeignPeriodRt : GetCRMAgentYearRt {

        [DataMember]
        public string pType { get; set; }
    }
}