using RollsMary.Share.Helper;
using System;

namespace RollsMary.WebAPI.BNU.Models {

    public class NewCardRt : WsMsg {
        public long formId { get; set; }
        public string agentCodeIn { get; set; }
        public string memberNo  { get; set; }
        public string firstName { get; set; }
        public string lastName { get; set; }
        public string nameOnCard { get; set; }
        public string gender { get; set; }
        public DateTime birthday { get; set; }
        public string telCountryCode { get; set; }
        public string telNum { get; set; }
        public string idNo { get; set; }
        public string status { get; set; }
        public decimal credit{ get; set; }
        public string result { get; set; }
        public string reason { get; set; }
        public string licenseKey { get; set; }

        public NewCardRt() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    public class CreditChangeRt : WsMsg {
        public long formId { get; set; }
        public string agentCodeIn { get; set; }
        public string memberNo { get; set; }
        public decimal credit { get; set; }
        public string result { get; set; }
        public string reason { get; set; }
        public string licenseKey { get; set; }

        public CreditChangeRt() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    public class CardProfileRt : WsMsg {
        public string agentCodeIn { get; set; }
        public string memberNo { get; set; }
        public string firstName { get; set; }
        public string lastName { get; set; }
        public string nameOnCard { get; set; }
        public string gender { get; set; }
        public DateTime birthday { get; set; }
        public string telCountryCode { get; set; }
        public string telNum { get; set; }
        public string idNo { get; set; }
        public string status { get; set; }
        public string licenseKey { get; set; }

        public CardProfileRt() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }

    public class CardExpenseRt : WsMsg {
        public string agentCodeIn { get; set; }
        public string memberNo { get; set; }
        public string transMemberNo { get; set; }
        public DateTime transDate { get; set; }
        public string transCurrency { get; set; }
        public decimal transAmount { get; set; }
        public string transType { get; set; }
        public string transId { get; set; }
        public string licenseKey { get; set; }

        public CardExpenseRt() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }
}