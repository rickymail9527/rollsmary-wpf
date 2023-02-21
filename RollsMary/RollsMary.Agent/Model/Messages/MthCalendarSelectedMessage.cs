using RollsMary.Share.Models;
using System;

namespace RollsMary.Agent.Model {
    public class MthCalendarSelectedMessage : ModelBase {

        public DateTime pDateTime { get; set; }
        public bool pIsCalendarFormat { get; set; }
    }
}
