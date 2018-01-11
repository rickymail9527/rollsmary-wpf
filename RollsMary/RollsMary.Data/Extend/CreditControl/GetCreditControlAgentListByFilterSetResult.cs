using RollsMary.Share.Global.Constants;
using System;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.CreditControlContext {

	public partial class GetCreditControlAgentListByFilterSetResult {
		private string _wTitle;
		private decimal _wIOUExcludeFrozenAmtHKD;

		[DataMember]
		public string wTitle {
			get { return string.Format("{0} {1}", wAgentCode_Display, wAgentCName); }
			set { _wTitle = value; }
		}

		[DataMember]
		public decimal wIOUExcludeFrozenAmtHKD {
			get { return (wAmountHKD ?? 0) - (wIsFreezedAmtHKD ?? 0); }
			set { _wIOUExcludeFrozenAmtHKD = value; }
		}

		[DataMember]
		public string wCannotContactDateStr {
			get { return (wCannotContactDate == null) ? "----" : (wCannotContactDate ?? DateTime.Now).ToString(ConstantString.STR_DATE); }
			set { }
		}

		[DataMember]
		public string wLastAppointmentDateStr {
			get { return (wLastAppointmentDate == null) ? "----" : (wLastAppointmentDate ?? DateTime.Now).ToString(ConstantString.STR_DATE); }
			set { }
		}

		[DataMember]
		public string wLastSolutionExpDateStr {
			get { return (wLastSolutionExpDate == null) ? "----" : (wLastSolutionExpDate ?? DateTime.Now).ToString(ConstantString.STR_DATE); }
			set { }
		}

		[DataMember]
		public int wAppointmentCount_Success {
			get { return (wAppointmentCount ?? 0) - (wFailCount ?? 0); }
			set { }
		}

		[DataMember]
		public Visibility wVisResponse {
			get { return (wCannotContactDateStr == "----") ? Visibility.Collapsed : Visibility.Visible; }
			set { }
		}

		[DataMember]
		public Visibility wNonVisResponse {
			get { return (wCannotContactDateStr == "----") ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

		[DataMember]
		public Visibility wVisAppointment {
			get { return (wLastAppointmentDateStr == "----") ? Visibility.Collapsed : Visibility.Visible; }
			set { }
		}

		[DataMember]
		public Visibility wNonVisAppointment {
			get { return (wLastAppointmentDateStr == "----") ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

		[DataMember]
		public Visibility wVisSolusion {
			get { return (wLastSolutionExpDateStr == "----") ? Visibility.Collapsed : Visibility.Visible; }
			set { }
		}

		[DataMember]
		public Visibility wNonVisSolusion {
			get { return (wLastSolutionExpDateStr == "----") ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

		[DataMember]
		public Visibility wVisHasPlan {
			get { return (wHasPlan == 'Y') ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

		[DataMember]
		public Visibility wVisNoPlan {
			get { return (wHasPlan == 'N') ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

		[DataMember]
		public Visibility wVisFailPlan {
			get { return (wHasPlan == 'F') ? Visibility.Visible : Visibility.Collapsed; }
			set { }
		}

	}
}