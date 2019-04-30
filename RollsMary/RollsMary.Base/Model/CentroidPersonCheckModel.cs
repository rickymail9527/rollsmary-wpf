using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;

namespace RollsMary.Base.Model {

    public class CentroidPersonCheckModel : ModelBase {
        public string JunketCode { get; set; }

        public string AgentCodeIn { get; set; }

        public string AgentCode { get; set; }

        public string AgentName { get; set; }

        public string IDType { get; set; }

        public string IDNo { get; set; }

        public DateTime Birthdate { get; set; }
    }
}