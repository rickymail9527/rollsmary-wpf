using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SetCustomerRt {
        public List<GetCustomer_ByRowID_WebApiResult> pCustomerData { get; set; }

        public List<GetUsrSMSGroupSet_WebApiResult> pUsrSMSGroupSetData { get; set; }

        public List<GetUsrSMSTel_ByUser_WebApiResult> pUsrSMSTel_ByUserData { get; set; }
    }
}