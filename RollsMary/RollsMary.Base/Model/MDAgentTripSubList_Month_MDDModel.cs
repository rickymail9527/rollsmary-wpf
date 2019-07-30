using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.Model {
    public class MDAgentTripSubList_Month_MDDModel {


        public DateTime wStartDateTime { get; set; }
        public int wCount { get; set; }

        private List<MDAgentTripSubDtlList_Month_MDDModel> _MDAgentTripSubDtlList;
        public List<MDAgentTripSubDtlList_Month_MDDModel> MDAgentTripSubDtlList {
            get { return _MDAgentTripSubDtlList; }
            set {
                _MDAgentTripSubDtlList = value;

                if (_MDAgentTripSubDtlList != null) {
                    wStartDateTime = _MDAgentTripSubDtlList.Select(s => s.wStartDateTime).FirstOrDefault();
                    wCount = _MDAgentTripSubDtlList.Count();
                }

            }
        }



    }
}
