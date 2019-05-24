using System.Runtime.Serialization;


namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranPlayTypeInfoListResult {
        [DataMember]
        public string RecordState { get; set; }

        [DataMember]
        public string IsCallApiFundInBPlayInfo { get; set; }
    }
}
