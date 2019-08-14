using System;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.DataContext.ApiSCDataContext {

    public partial class GetAgent_ByKeyResult {
        private string _wSync_IMMEDIATE = "N";

        [DataMember]
        public string wSync_IMMEDIATE {
            get { return _wSync_IMMEDIATE ?? "N"; }
            set { _wSync_IMMEDIATE = value; }
        }
    }


}