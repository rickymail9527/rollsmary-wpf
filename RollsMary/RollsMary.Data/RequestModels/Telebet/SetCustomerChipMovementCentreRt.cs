using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetCustomerChipMovementCentreRt : BaseListRt {
        [DataMember]
        public List<GetCustomerChipTranByRowID_TelebetResult> pCustomerChipTranDataList { get; set; }

        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        public char pTryRun { get; set; }

    }

}
