using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SetSMSPreviewModel {
        public long RowID { get; set; }

        /// <summary>
        /// 使用 Global.Constants SMSTemplateType
        /// <para>SMSTemplateType.</para>
        /// </summary>
        public string SMSType { get; set; }

        public string pActionType { get; set; }

        public string wAgentCodeIn { get; set; }
        
        public string pTelNo { get; set; }    

        public object pData { get; set; }

        public List<object> pDataLst { get; set; }
      
        public long? pUpdBy { get; set; }          

        public string pGuid { get; set; }	

		public string pExtNo { get; set; }     
   
        public string pLangCd { get; set; }		
    }
}