using System.ComponentModel;
namespace RollsMary.Agent.Model {

    public class AgentSummaryCreditInfoModel {

        public string wTypeCode { get; set; }
        public string wType { get; set; }
        public decimal? wAmount { get; set;}
        public decimal? wIOUNotExpired { get; set; }
        public decimal? wIOUExpired { get; set; }
        public decimal? wIOU { get; set; }
        public decimal? wBalance { get; set; }

        public decimal? wAmount_p { get; set; }
        public decimal? wIOUNotExpired_p { get; set; }
        public decimal? wIOUExpired_p { get; set; }
        public decimal? wIOU_p { get; set; }

        [DefaultValue(false)]
        public bool wVis_Amount_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOUNotExpired_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOUExpired_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOU_p { get; set; }


        public decimal? wIOUNotExpired_loan { get; set; }
        public decimal? wIOUExpired_loan { get; set; }
        public decimal? wIOU_loan { get; set; }
        public decimal? wIOU_Store { get; set; }
        public decimal? wIOU_NSettle { get; set; }

        public decimal? wIOUNotExpired_loan_p { get; set; }
        public decimal? wIOUExpired_loan_p { get; set; }
        public decimal? wIOU_loan_p { get; set; }
        public decimal? wIOU_Store_p { get; set; }
        public decimal? wIOU_NSettle_p { get; set; }

        [DefaultValue(false)]
        public bool wVis_IOUNotExpired_loan_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOUExpired_loan_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOU_loan_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOU_Store_p { get; set; }
        [DefaultValue(false)]
        public bool wVis_IOU_NSettle_p { get; set; }

        public string wURemark { get; set; }


    }
}