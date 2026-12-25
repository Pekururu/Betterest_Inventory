    // 4. Search & reset
    (_d displayCtrl 9412) ctrlSetText "6.5";
    sleep 0.85;
    diag_log format ["QOL search=%1", call _sizes];
    diag_log "SHOT SEARCH";
    sleep 3.0;
    (_d displayCtrl 9412) ctrlSetText "";
    sleep 0.85;
    diag_log format ["QOL reset=%1", call _sizes];
