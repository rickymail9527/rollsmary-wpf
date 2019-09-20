using System;

namespace RollsMary.SignalR.Model.SUNERP {
    public class SUNERPDataAnalyseBaseModel {
        public long RowID { get; set; }

        /// <summary>
        /// DataType is set during Query Notification process
        /// </summary>
        public string DataType { get; set; }

        /// <summary>
        /// Company Number return from Analyse Query
        /// </summary>
        public int CompNo { get; set; }

        public string CageCodeIn { get; set; }

        /// <summary>
        /// Line Group return from Analyse Query
        /// </summary>
        public int LineGrp { get; set; }

        /// <summary>
        /// Shift Date of the update
        /// </summary>
        public DateTime ShiftDate { get; set; }


        /// <summary>
        /// Shift of the update
        /// </summary>
        public char? Shift { get; set; }

        /// <summary>
        /// Date time when it being updated 
        /// </summary>
        public DateTime UpdDT { get; set; }

        /// <summary>
        /// Name of user that perform action
        /// </summary>
        public string UpdByName { get; set; }
    }
}
