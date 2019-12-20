namespace RollsMary.Base.BaseService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetCalendarInfoListResult {

        public bool AllDay { get; set; }
        public string AppointmentId { get; set; }
        public string Status { get; set; }
        public string Label { get; set; }
        public string RecurrenceInfo { get; set; }
        public string ReminderInfo { get; set; }
        public string TimeZoneId { get; set; }


    }
}