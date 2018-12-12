using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using System;

namespace RollsMary.Expense.Model {
    public class BTMVisaCardModel : ModelBase {

        public long RowId { get; set; }

        public string pTableName { get; set; }

        public char pActionType { get; set; }

        public long wFormId { get; set; }

        public string wFormNo { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Old { get; set; }

        public char wGender { get; set; }

        public DateTime wBirthDay { get; set; }

        public string wCName_First { get; set; }

        public string wCName_Last { get; set; }

        public string wCardCodeIn { get; set; }

        public string wCardNo { get; set; }

        public int wCompNo { get; set; }

        public decimal wCreditAmt { get; set; }

        public int wCardCollection { get; set; }

        public string wEName_First { get; set; }

        public string wEName_Last { get; set; }

        public string wNameOnCard { get; set; }

        public string wIdNo { get; set; }

        public string wMainCardCodeIn { get; set; }

        public string wRemark { get; set; }

        public string wTelCountryCode { get; set; }

        public string wTelNo { get; set; }

        public long wUpdBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public DateTime wCurDateTime { get; set; }

        public char wStatus { get; set; }

        public char wApplicationType { get; set; }
    }
}
