Scriptname BBS_SourceData extends Quest

; Generated from tools/data/porcpubes_playlist.json and
; tools/data/pubes_forever_playlist.json. Do not edit by hand.
; Re-run tools/generate_playlist.py.
;
; 0: PorcPubes (Blonde) - 19 steps - porcPubes.esp, porcPubes.esl
; 1: PorcPubes (Brunette) - 19 steps - porcPubes.esp, porcPubes.esl
; 2: PorcPubes (Ginger) - 19 steps - porcPubes.esp, porcPubes.esl
; 3: Pubes Forever - 15 steps - lnrLMFO4AllInOne-PubesForeverOverlays.esl

Int Function Count() global
    Return 4
EndFunction

String Function Name(Int i) global
    If i == 0
        Return "PorcPubes (Blonde)"
    ElseIf i == 1
        Return "PorcPubes (Brunette)"
    ElseIf i == 2
        Return "PorcPubes (Ginger)"
    EndIf
    Return "Pubes Forever"
EndFunction

String[] Function Plugins(Int i) global
    If i == 0
        String[] p0 = new String[2]
        p0[0] = "porcPubes.esp"
        p0[1] = "porcPubes.esl"
        Return p0
    ElseIf i == 1
        String[] p1 = new String[2]
        p1[0] = "porcPubes.esp"
        p1[1] = "porcPubes.esl"
        Return p1
    ElseIf i == 2
        String[] p2 = new String[2]
        p2[0] = "porcPubes.esp"
        p2[1] = "porcPubes.esl"
        Return p2
    ElseIf i == 3
        String[] p3 = new String[1]
        p3[0] = "lnrLMFO4AllInOne-PubesForeverOverlays.esl"
        Return p3
    EndIf

    String[] fallback = new String[2]
    fallback[0] = "porcPubes.esp"
    fallback[1] = "porcPubes.esl"
    Return fallback
EndFunction

String[] Function Playlist(Int i) global
    If i == 0
        String[] a0 = new String[19]
        a0[0] = "Pubic4blond_20"
        a0[1] = "Pubic4blond_10"
        a0[2] = "Pubic4blond_08"
        a0[3] = "Pubic4blond_14"
        a0[4] = "Pubic4blond_07"
        a0[5] = "Pubic4blond_13"
        a0[6] = "Pubic4blond_06"
        a0[7] = "Pubic4blond_18"
        a0[8] = "Pubic4blond_12"
        a0[9] = "Pubic4blond_11"
        a0[10] = "Pubic4blond_21"
        a0[11] = "Pubic4blond_22"
        a0[12] = "Pubic4blond_09"
        a0[13] = "Pubic4blond_16"
        a0[14] = "Pubic4blond_19"
        a0[15] = "Pubic4blond_04"
        a0[16] = "Pubic4blond_05"
        a0[17] = "Pubic4blond_02"
        a0[18] = "Pubic4blond_01"
        Return a0
    ElseIf i == 1
        String[] a1 = new String[19]
        a1[0] = "Pubic4brun_20"
        a1[1] = "Pubic4brun_10"
        a1[2] = "Pubic4brun_08"
        a1[3] = "Pubic4brun_14"
        a1[4] = "Pubic4brun_07"
        a1[5] = "Pubic4brun_13"
        a1[6] = "Pubic4brun_06"
        a1[7] = "Pubic4brun_18"
        a1[8] = "Pubic4brun_12"
        a1[9] = "Pubic4brun_11"
        a1[10] = "Pubic4brun_21"
        a1[11] = "Pubic4brun_22"
        a1[12] = "Pubic4brun_09"
        a1[13] = "Pubic4brun_16"
        a1[14] = "Pubic4brun_19"
        a1[15] = "Pubic4brun_04"
        a1[16] = "Pubic4brun_05"
        a1[17] = "Pubic4brun_02"
        a1[18] = "Pubic4brun_01"
        Return a1
    ElseIf i == 2
        String[] a2 = new String[19]
        a2[0] = "Pubic4ginger_20"
        a2[1] = "Pubic4ginger_10"
        a2[2] = "Pubic4ginger_08"
        a2[3] = "Pubic4ginger_14"
        a2[4] = "Pubic4ginger_07"
        a2[5] = "Pubic4ginger_13"
        a2[6] = "Pubic4ginger_06"
        a2[7] = "Pubic4ginger_18"
        a2[8] = "Pubic4ginger_12"
        a2[9] = "Pubic4ginger_11"
        a2[10] = "Pubic4ginger_21"
        a2[11] = "Pubic4ginger_22"
        a2[12] = "Pubic4ginger_09"
        a2[13] = "Pubic4ginger_16"
        a2[14] = "Pubic4ginger_19"
        a2[15] = "Pubic4ginger_04"
        a2[16] = "Pubic4ginger_05"
        a2[17] = "Pubic4ginger_02"
        a2[18] = "Pubic4ginger_01"
        Return a2
    ElseIf i == 3
        String[] a3 = new String[15]
        a3[0] = "AncientKane_Trimmed10"
        a3[1] = "AncientKane_Trimmed09"
        a3[2] = "AncientKane_Trimmed08"
        a3[3] = "AncientKane_Trimmed07"
        a3[4] = "AncientKane_Trimmed02"
        a3[5] = "AncientKane_Classic01"
        a3[6] = "AncientKane_Classic04"
        a3[7] = "AncientKane_Classic02"
        a3[8] = "AncientKane_Classic05"
        a3[9] = "AncientKane_Classic03"
        a3[10] = "AncientKane_SuperHairy01"
        a3[11] = "AncientKane_SuperHairy02"
        a3[12] = "AncientKane_SuperHairy03"
        a3[13] = "AncientKane_SuperHairy04"
        a3[14] = "AncientKane_SuperHairy05"
        Return a3
    EndIf

    String[] fallback = new String[19]
    fallback[0] = "Pubic4blond_20"
    fallback[1] = "Pubic4blond_10"
    fallback[2] = "Pubic4blond_08"
    fallback[3] = "Pubic4blond_14"
    fallback[4] = "Pubic4blond_07"
    fallback[5] = "Pubic4blond_13"
    fallback[6] = "Pubic4blond_06"
    fallback[7] = "Pubic4blond_18"
    fallback[8] = "Pubic4blond_12"
    fallback[9] = "Pubic4blond_11"
    fallback[10] = "Pubic4blond_21"
    fallback[11] = "Pubic4blond_22"
    fallback[12] = "Pubic4blond_09"
    fallback[13] = "Pubic4blond_16"
    fallback[14] = "Pubic4blond_19"
    fallback[15] = "Pubic4blond_04"
    fallback[16] = "Pubic4blond_05"
    fallback[17] = "Pubic4blond_02"
    fallback[18] = "Pubic4blond_01"
    Return fallback
EndFunction

String[] Function KnownAll() global
    String[] k = new String[95]
    k[0] = "Pubic4blond_01"
    k[1] = "Pubic4blond_02"
    k[2] = "Pubic4blond_03"
    k[3] = "Pubic4blond_04"
    k[4] = "Pubic4blond_05"
    k[5] = "Pubic4blond_06"
    k[6] = "Pubic4blond_07"
    k[7] = "Pubic4blond_08"
    k[8] = "Pubic4blond_09"
    k[9] = "Pubic4blond_10"
    k[10] = "Pubic4blond_11"
    k[11] = "Pubic4blond_12"
    k[12] = "Pubic4blond_13"
    k[13] = "Pubic4blond_14"
    k[14] = "Pubic4blond_15"
    k[15] = "Pubic4blond_16"
    k[16] = "Pubic4blond_17"
    k[17] = "Pubic4blond_18"
    k[18] = "Pubic4blond_19"
    k[19] = "Pubic4blond_20"
    k[20] = "Pubic4blond_21"
    k[21] = "Pubic4blond_22"
    k[22] = "Pubic4blond_23"
    k[23] = "Pubic4blond_24"
    k[24] = "Pubic4blond_25"
    k[25] = "Pubic4brun_01"
    k[26] = "Pubic4brun_02"
    k[27] = "Pubic4brun_03"
    k[28] = "Pubic4brun_04"
    k[29] = "Pubic4brun_05"
    k[30] = "Pubic4brun_06"
    k[31] = "Pubic4brun_07"
    k[32] = "Pubic4brun_08"
    k[33] = "Pubic4brun_09"
    k[34] = "Pubic4brun_10"
    k[35] = "Pubic4brun_11"
    k[36] = "Pubic4brun_12"
    k[37] = "Pubic4brun_13"
    k[38] = "Pubic4brun_14"
    k[39] = "Pubic4brun_15"
    k[40] = "Pubic4brun_16"
    k[41] = "Pubic4brun_17"
    k[42] = "Pubic4brun_18"
    k[43] = "Pubic4brun_19"
    k[44] = "Pubic4brun_20"
    k[45] = "Pubic4brun_21"
    k[46] = "Pubic4brun_22"
    k[47] = "Pubic4brun_23"
    k[48] = "Pubic4brun_24"
    k[49] = "Pubic4brun_25"
    k[50] = "Pubic4ginger_01"
    k[51] = "Pubic4ginger_02"
    k[52] = "Pubic4ginger_03"
    k[53] = "Pubic4ginger_04"
    k[54] = "Pubic4ginger_05"
    k[55] = "Pubic4ginger_06"
    k[56] = "Pubic4ginger_07"
    k[57] = "Pubic4ginger_08"
    k[58] = "Pubic4ginger_09"
    k[59] = "Pubic4ginger_10"
    k[60] = "Pubic4ginger_11"
    k[61] = "Pubic4ginger_12"
    k[62] = "Pubic4ginger_13"
    k[63] = "Pubic4ginger_14"
    k[64] = "Pubic4ginger_15"
    k[65] = "Pubic4ginger_16"
    k[66] = "Pubic4ginger_17"
    k[67] = "Pubic4ginger_18"
    k[68] = "Pubic4ginger_19"
    k[69] = "Pubic4ginger_20"
    k[70] = "Pubic4ginger_21"
    k[71] = "Pubic4ginger_22"
    k[72] = "Pubic4ginger_23"
    k[73] = "Pubic4ginger_24"
    k[74] = "Pubic4ginger_25"
    k[75] = "AncientKane_Trimmed01"
    k[76] = "AncientKane_Trimmed02"
    k[77] = "AncientKane_Trimmed03"
    k[78] = "AncientKane_Trimmed04"
    k[79] = "AncientKane_Trimmed05"
    k[80] = "AncientKane_Trimmed06"
    k[81] = "AncientKane_Trimmed07"
    k[82] = "AncientKane_Trimmed08"
    k[83] = "AncientKane_Trimmed09"
    k[84] = "AncientKane_Trimmed10"
    k[85] = "AncientKane_Classic01"
    k[86] = "AncientKane_Classic02"
    k[87] = "AncientKane_Classic03"
    k[88] = "AncientKane_Classic04"
    k[89] = "AncientKane_Classic05"
    k[90] = "AncientKane_SuperHairy01"
    k[91] = "AncientKane_SuperHairy02"
    k[92] = "AncientKane_SuperHairy03"
    k[93] = "AncientKane_SuperHairy04"
    k[94] = "AncientKane_SuperHairy05"
    Return k
EndFunction
