using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

	public partial class GetRptMthEndExpenseSumResult {
		private string _wFxRateStr;

		[DataMember]
		public string wFxRateStr
		{
			get
			{
				return "(HKD 1 : " + wCurCode + " " + (wFxRateDivide ?? 1).ToString("#,##0.######") + ")";
			}
			set {; }
		}
	}
}