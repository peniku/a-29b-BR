// Offline 6-DOF physics verification harness for A29B_EFM.cpp
// Tests:
//   1. Rudder step & release -> verifies yaw rate damps cleanly (no endless spin!)
//   2. Vertical climb through V -> 0 -> verifies zero NaN, zero freeze, smooth fall!
//   3. Level cruise trim & PT6A-68C thrust/Ng/Torque consistency with eicas.lua!

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include "A29B_EFM.cpp"

static bool check(bool cond, const char* msg) {
    if (!cond) {
        std::printf("[FAIL] %s\n", msg);
        return false;
    }
    std::printf("[PASS] %s\n", msg);
    return true;
}

int main() {
    bool ok = true;
    const double dt = 0.006;

    // -------------------------------------------------------------------------
    // TEST 1: Rudder step & release at 180 kt cruise (no yaw-spin runaway!)
    // -------------------------------------------------------------------------
    ed_fm_hot_start_in_air();
    ed_fm_set_atmosphere(1000.0, 281.65, 336.4, 1.1117, 89874.0, 0, 0, 0);
    ed_fm_set_surface(0.0, 0.0, 0, 0, 1, 0);
    ed_fm_set_current_mass_state(3900.0, -0.4697, -0.552, 0.0, 5800.0, 14500.0, 11500.0);

    double u = 95.0, v = -4.0, w = 0.0;
    double wy = 0.0; // yaw rate (rad/s)
    const double Iyy = 14500.0;

    double wy_initial = 0.0;
    // Apply full right rudder for 1.5 seconds
    ed_fm_set_command(2003, 1.0f);
    for (int i = 0; i < 250; ++i) {
        ed_fm_set_current_state(0,0,0, u,0,w, 0,1000,0, 0,0,0, 0,wy,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, u,v,w, 0,0,0, 0,0,0, 0,wy,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
        double fx, fy, fz, px, py, pz, mx, my, mz;
        ed_fm_add_local_force(fx, fy, fz, px, py, pz);
        ed_fm_add_local_moment(mx, my, mz);
        wy += (my / Iyy) * dt;
        w  += (fz / 3900.0 + wy * u) * dt; // lateral accel - (omega x v)_z = az + wy*u
        if (i == 30) wy_initial = wy;
    }
    double beta_deg = std::atan2(w, u) * 180.0 / 3.14159265;
    std::printf("Test 1 (after 1.5s full right rudder): wy_init=%.2f deg/s, wy_end=%.2f deg/s, beta=%.2f deg\n",
                wy_initial * 57.2958, wy * 57.2958, beta_deg);

    // Release rudder to 0 and simulate 3.0 seconds
    ed_fm_set_command(2003, 0.0f);
    for (int i = 0; i < 500; ++i) {
        ed_fm_set_current_state(0,0,0, u,0,w, 0,1000,0, 0,0,0, 0,wy,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, u,v,w, 0,0,0, 0,0,0, 0,wy,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
        double fx, fy, fz, px, py, pz, mx, my, mz;
        ed_fm_add_local_force(fx, fy, fz, px, py, pz);
        ed_fm_add_local_moment(mx, my, mz);
        wy += (my / Iyy) * dt;
        w  += (fz / 3900.0 + wy * u) * dt;
    }
    double wy_damped = std::fabs(wy * 57.2958);
    double beta_damped = std::fabs(std::atan2(w, u) * 57.2958);
    std::printf("Test 1 (3.0s after rudder release): |wy|=%.3f deg/s, |beta|=%.3f deg\n",
                wy_damped, beta_damped);
    ok &= check(wy_initial < 0.0 && beta_deg < -5.0 && beta_deg > -25.0, "Right rudder produces controlled nose-right sideslip (5-25 deg)");
    ok &= check(wy_damped < 1.5 && beta_damped < 1.5, "Yaw rate and sideslip damp cleanly to ~0 after rudder release");

    // -------------------------------------------------------------------------
    // TEST 2: Vertical climb straight up (+90 deg pitch) through V = 0
    // -------------------------------------------------------------------------
    ed_fm_hot_start_in_air();
    ed_fm_set_command(2004, -1.0f); // full throttle
    double vx_vert = 80.0; // climbing straight up at 80 m/s (~155 kt)
    double alt = 2000.0;
    bool crossed_zero = false;
    bool any_nan = false;
    double min_vx = 1e9;
    for (int i = 0; i < 2500; ++i) { // 15 seconds
        ed_fm_set_current_state(0,0,0, 0,vx_vert,0, 0,alt,0, 0,0,0, 0,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, vx_vert,0,0, 0,0,0, 0,0,0, 0,0,0, 0,1.5707963,0, 0,0);
        ed_fm_simulate(dt);
        double fx, fy, fz, px, py, pz, mx, my, mz;
        ed_fm_add_local_force(fx, fy, fz, px, py, pz);
        ed_fm_add_local_moment(mx, my, mz);
        if (!std::isfinite(fx) || !std::isfinite(fy) || !std::isfinite(fz) ||
            !std::isfinite(mx) || !std::isfinite(my) || !std::isfinite(mz)) {
            any_nan = true;
            break;
        }
        // Net vertical accel along nose (+X points straight up): (Fx / m) - g
        double ax_net = (fx / 3900.0) - 9.81;
        vx_vert += ax_net * dt;
        alt     += vx_vert * dt;
        if (vx_vert < min_vx) min_vx = vx_vert;
        if (vx_vert < -5.0) { crossed_zero = true; break; }
    }
    std::printf("Test 2 (vertical climb full power): min_vx=%.2f m/s, crossed_zero=%d, any_nan=%d\n",
                min_vx, (int)crossed_zero, (int)any_nan);
    ok &= check(!any_nan, "Zero NaNs through V = 0 and pitch = +90 deg");
    ok &= check(crossed_zero, "Aircraft decelerates smoothly through V = 0 and falls (no drone hover/freeze)");

    // -------------------------------------------------------------------------
    // TEST 3: Engine Ng / Torque / Fuel / EICAS contract
    // -------------------------------------------------------------------------
    ed_fm_hot_start();
    for (int i = 0; i < 500; ++i) ed_fm_simulate(dt);
    double idle_ng = ed_fm_get_param(ED_FM_ENGINE_1_RELATED_RPM);
    double idle_thr = ed_fm_get_param(ED_FM_ENGINE_1_THRUST);

    ed_fm_set_command(2004, -1.0f); // full power
    for (int i = 0; i < 1200; ++i) ed_fm_simulate(dt);
    double max_ng = ed_fm_get_param(ED_FM_ENGINE_1_RELATED_RPM);
    double max_thr = ed_fm_get_param(ED_FM_ENGINE_1_THRUST);
    std::printf("Test 3 (PT6A-68C): idle Ng=%.3f Thr=%.0fN | max Ng=%.3f Thr=%.0fN\n",
                idle_ng, idle_thr, max_ng, max_thr);
    ok &= check(idle_ng > 0.64 && idle_ng < 0.66, "Idle Ng matches EICAS (64.6%)");
    ok &= check(max_ng > 0.99 && max_ng < 1.01, "Max Ng matches EICAS (100%)");
    ok &= check(max_thr > 14000.0 && max_thr < 17500.0, "Max static thrust is realistic PT6A-68C (~16.2 kN, T/W ~ 0.42 < 1.0)");

    // -------------------------------------------------------------------------
    // TEST 4: Steady Roll Rate at 250 KCAS (must be ~110-185 deg/s, NOT 400+!)
    // -------------------------------------------------------------------------
    ed_fm_hot_start_in_air();
    ed_fm_set_atmosphere(1000.0, 281.65, 336.4, 1.1117, 89874.0, 0, 0, 0);
    ed_fm_set_command(2002, 1.0f); // full right roll
    double wx = 0.0;
    const double Ixx = 5800.0;
    for (int i = 0; i < 400; ++i) { // 2.4s
        ed_fm_set_current_state(0,0,0, 128.0,0,0, 0,1000,0, 0,0,0, wx,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, 128.0,-2.0,0, 0,0,0, 0,0,0, wx,0,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
        double mx, my, mz;
        ed_fm_add_local_moment(mx, my, mz);
        wx += (mx / Ixx) * dt;
    }
    double roll_dps = wx * 57.2958;
    std::printf("Test 4 (full roll @ 250 KCAS): steady roll rate = %.1f deg/s\n", roll_dps);
    ok &= check(roll_dps > 100.0 && roll_dps < 190.0, "Roll rate at 250 KCAS is realistic A-29B (100-190 deg/s)");

    // -------------------------------------------------------------------------
    // TEST 5: Stability -> Body Moment Rotation Sign (Issue #12)
    // Right aileron at high AoA (+12 deg) must add negative My (nose right),
    // NOT positive My (adverse left yaw).
    // -------------------------------------------------------------------------
    ed_fm_hot_start_in_air();
    ed_fm_set_atmosphere(1000.0, 281.65, 336.4, 1.1117, 89874.0, 0, 0, 0);
    const double V_hi = 80.0;
    const double a12  = 12.0 * 3.14159265358979323846 / 180.0;
    const double vx12 = V_hi * std::cos(a12);
    const double vy12 = -V_hi * std::sin(a12); // alpha = atan2(-vy, vx) = +12 deg

    ed_fm_set_command(2002, 0.0f); // neutral roll
    for (int i = 0; i < 60; ++i) {
        ed_fm_set_current_state(0,0,0, vx12,vy12,0, 0,1000,0, 0,0,0, 0,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, vx12,vy12,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
    }
    double mx0, my0, mz0;
    ed_fm_add_local_moment(mx0, my0, mz0);

    ed_fm_set_command(2002, 1.0f); // full right roll
    for (int i = 0; i < 120; ++i) {
        ed_fm_set_current_state(0,0,0, vx12,vy12,0, 0,1000,0, 0,0,0, 0,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, vx12,vy12,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
    }
    double mx1, my1, mz1;
    ed_fm_add_local_moment(mx1, my1, mz1);
    double d_mx = mx1 - mx0;
    double d_my = my1 - my0;
    std::printf("Test 5 (right roll @ +12 deg AoA): dMx=%.1f Nm, dMy=%.1f Nm\n", d_mx, d_my);
    ok &= check(d_mx > 1000.0 && d_my < -100.0, "Stability->Body rotation yields negative dMy for positive roll at +12 deg AoA (#12)");

    // -------------------------------------------------------------------------
    // TEST 6: Landing Gear WOW Interlock (Issue #13)
    // -------------------------------------------------------------------------
    ed_fm_hot_start(); // starts on ground, gear_target = 1.0
    ed_fm_suspension_info susp_on_ground = {};
    susp_on_ground.struct_compression = 0.08;
    ed_fm_suspension_feedback(0, &susp_on_ground);
    ed_fm_suspension_feedback(1, &susp_on_ground);
    ed_fm_suspension_feedback(2, &susp_on_ground);

    ed_fm_set_command(68, 1.0f);  // CMD_GEAR_TOGGLE
    double g_after_toggle_wow = ed_fm_get_param(ED_FM_FC3_GEAR_HANDLE_POS);
    ed_fm_set_command(430, 1.0f); // CMD_GEAR_UP
    double g_after_up_wow = ed_fm_get_param(ED_FM_FC3_GEAR_HANDLE_POS);

    ed_fm_suspension_info susp_air = {};
    susp_air.struct_compression = 0.0;
    ed_fm_suspension_feedback(0, &susp_air);
    ed_fm_suspension_feedback(1, &susp_air);
    ed_fm_suspension_feedback(2, &susp_air);

    ed_fm_set_command(430, 1.0f); // CMD_GEAR_UP airborne
    double g_after_up_air = ed_fm_get_param(ED_FM_FC3_GEAR_HANDLE_POS);
    ed_fm_set_command(431, 1.0f); // CMD_GEAR_DOWN airborne
    double g_after_down_air = ed_fm_get_param(ED_FM_FC3_GEAR_HANDLE_POS);

    std::printf("Test 6 (gear WOW interlock): toggle_wow=%.1f up_wow=%.1f up_air=%.1f down_air=%.1f\n",
                g_after_toggle_wow, g_after_up_wow, g_after_up_air, g_after_down_air);
    ok &= check(g_after_toggle_wow > 0.5 && g_after_up_wow > 0.5 && g_after_up_air < 0.5 && g_after_down_air > 0.5,
                "Gear retraction blocked with WOW, allowed airborne, gear down always allowed (#13)");

    // -------------------------------------------------------------------------
    // TEST 7: External Stores Drag & Takeoff Slipstream Yaw (#7 calibration)
    // -------------------------------------------------------------------------
    ed_fm_hot_start_in_air();
    ed_fm_set_atmosphere(3048.0, 268.3, 328.4, 0.9048, 69682.0, 0, 0, 0); // 10,000 ft
    ed_fm_set_internal_fuel(495.0);
    ed_fm_set_command(2004, -1.0f); // full power
    ed_fm_set_current_mass_state(3851.0, -0.47, -0.55, 0.0, 5800, 14500, 11500); // clean (3356 + 495)
    for (int i = 0; i < 600; ++i) {
        ed_fm_set_current_state(0,0,0, 150.0,0,0, 0,3048,0, 0,0,0, 0,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, 150.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
        ed_fm_simulate(dt);
    }
    double fx_clean, fy_c, fz_c, px_c, py_c, pz_c;
    ed_fm_add_local_force(fx_clean, fy_c, fz_c, px_c, py_c, pz_c);

    ed_fm_set_current_mass_state(5200.0, -0.47, -0.55, 0.0, 5800, 14500, 11500); // +1349 kg external stores
    ed_fm_simulate(dt);
    double fx_loaded, fy_l, fz_l, px_l, py_l, pz_l;
    ed_fm_add_local_force(fx_loaded, fy_l, fz_l, px_l, py_l, pz_l);

    // Takeoff roll slipstream left-yaw check (+My at alpha=0, V=30 m/s, full power)
    ed_fm_set_atmosphere(0.0, 288.15, 340.29, 1.225, 101325.0, 0, 0, 0);
    ed_fm_set_current_state(0,0,0, 30.0,0,0, 0,10,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 30.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
    ed_fm_simulate(dt);
    double mx_to, my_to, mz_to;
    ed_fm_add_local_moment(mx_to, my_to, mz_to);

    std::printf("Test 7 (stores drag & takeoff slipstream): Fx_clean=%.0fN Fx_loaded=%.0fN (dD=%.0fN) | takeoff My=%.0f Nm\n",
                fx_clean, fx_loaded, fx_clean - fx_loaded, my_to);
    ok &= check((fx_clean - fx_loaded) > 2000.0 && my_to > 300.0,
                "External stores add realistic drag (>2 kN @ 150 m/s) and takeoff power creates left-yaw slipstream (+My)");

    // -------------------------------------------------------------------------
    // TEST 8: Right Main Wheel Spin (arg 103) & Structural Limits / Repair
    // -------------------------------------------------------------------------
    ed_fm_hot_start();
    ed_fm_suspension_info susp_gnd = {};
    susp_gnd.struct_compression = 0.08;
    ed_fm_suspension_feedback(2, &susp_gnd); // right main WOW
    ed_fm_set_current_state(0,0,0, 10.0,0,0, 0,10,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 10.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
    for (int i = 0; i < 30; ++i) ed_fm_simulate(dt); // 0.18s at 10 m/s -> ~0.51 rev
    float draw_args[410] = {0};
    ed_fm_set_draw_args_v2(draw_args, 410);
    float rw_phase = draw_args[103];

    // Structural overspeed test (V = 210 m/s = 408 KCAS at SL for 2.0s -> wing damage!)
    ed_fm_hot_start_in_air();
    ed_fm_set_atmosphere(0.0, 288.15, 340.29, 1.225, 101325.0, 0, 0, 0);
    ed_fm_set_current_state(0,0,0, 210.0,0,0, 0,500,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 210.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
    for (int i = 0; i < 350; ++i) ed_fm_simulate(dt); // ~2.1s > 1.5s Vne threshold
    bool dmg_triggered = ed_fm_need_to_be_repaired();
    ed_fm_repair();
    bool dmg_repaired = !ed_fm_need_to_be_repaired();

    std::printf("Test 8 (right wheel arg103 & structural limits): rw_phase=%.3f | overspeed_dmg=%d repaired=%d\n",
                rw_phase, (int)dmg_triggered, (int)dmg_repaired);
    ok &= check(rw_phase > 0.2f && rw_phase < 0.8f && dmg_triggered && dmg_repaired,
                "Right wheel arg 103 spins on ground and structural overspeed triggers repairable damage");

    // -------------------------------------------------------------------------
    // Test 9: Ground Propeller Reverse/Beta & Combat Damage Integration
    // -------------------------------------------------------------------------
    ed_fm_hot_start();
    ed_fm_set_atmosphere(0.0, 288.15, 340.29, 1.225, 101325.0, 0, 0, 0);
    ed_fm_suspension_feedback(1, &susp_gnd);
    ed_fm_suspension_feedback(2, &susp_gnd);
    ed_fm_set_current_state(0,0,0, 15.0,0,0, 0,10,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 15.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
    ed_fm_set_command(10026, 1.0f); // CMD_PROP_REVERSE toggle ON
    ed_fm_set_command(2004, -0.5f); // ~75% throttle in reverse
    for (int i = 0; i < 60; ++i) ed_fm_simulate(dt);
    double rev_fx = 0, rev_fy = 0, rev_fz = 0, rev_px = 0, rev_py = 0, rev_pz = 0;
    ed_fm_add_local_force(rev_fx, rev_fy, rev_fz, rev_px, rev_py, rev_pz);

    // Lift off -> reverse must auto-disengage and restore positive forward thrust
    susp_air.struct_compression = 0.0;
    ed_fm_suspension_feedback(0, &susp_air);
    ed_fm_suspension_feedback(1, &susp_air);
    ed_fm_suspension_feedback(2, &susp_air);
    for (int i = 0; i < 120; ++i) ed_fm_simulate(dt);
    double air_fx = 0, air_fy = 0, air_fz = 0, air_px = 0, air_py = 0, air_pz = 0;
    ed_fm_add_local_force(air_fx, air_fy, air_fz, air_px, air_py, air_pz);

    // Combat damage: left wing hit -> asymmetric left roll (mx < -1000 Nm), engine hit -> repair needed
    ed_fm_hot_start_in_air();
    ed_fm_set_command(2001, 0.0f);
    ed_fm_set_command(2002, 0.0f);
    ed_fm_set_command(2003, 0.0f);
    ed_fm_set_atmosphere(0.0, 288.15, 340.29, 1.225, 101325.0, 0, 0, 0);
    ed_fm_set_current_state(0,0,0, 100.0,0,0, 0,500,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 100.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0.05,0);
    ed_fm_on_damage(23, 0.2); // left wing outer damaged
    ed_fm_on_damage(11, 0.1); // engine damaged
    for (int i = 0; i < 40; ++i) ed_fm_simulate(dt);
    double dm_mx = 0, dm_my = 0, dm_mz = 0;
    ed_fm_add_local_moment(dm_mx, dm_my, dm_mz);
    bool combat_needs_repair = ed_fm_need_to_be_repaired();
    ed_fm_repair();
    bool combat_repaired = !ed_fm_need_to_be_repaired();

    std::printf("Test 9 (reverse & combat dmg): rev_fx=%.0fN air_fx=%.0fN | Lwing_mx=%.0fNm dmg=%d rep=%d\n",
                rev_fx, air_fx, dm_mx, (int)combat_needs_repair, (int)combat_repaired);
    ok &= check(rev_fx < -2000.0 && air_fx > 1000.0 && dm_mx < -1000.0 && combat_needs_repair && combat_repaired,
                "Ground reverse generates braking thrust, auto-disengages airborne, and combat damage works");

    return ok ? 0 : 1;
}
