using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

	public partial class GetSettleTranDtl_ReportResult {
		private string _wFxRateStr;

		[DataMember]
		public string wFxRateStr
		{
			get
			{
				return "(HKD 1 : "+wCurrCode + " "  +(wFxRateDivide ?? 1).ToString("#,##0.######")+ ")";
			}
			set {; }
		}
	}
}