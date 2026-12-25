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
    double idle_ng = ed_fm_get_param(ED_FM_ENGINE_1_CORE_RELATED_RPM);
    double idle_thr = ed_fm_get_param(ED_FM_ENGINE_1_THRUST);

    ed_fm_set_command(2004, -1.0f); // full power
    for (int i = 0; i < 1200; ++i) ed_fm_simulate(dt);
    double max_ng = ed_fm_get_param(ED_FM_ENGINE_1_CORE_RELATED_RPM);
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
    ed_fm_set_current_state(0,0,0, 5.0,0,0, 0,10,0, 0,0,0, 0,0,0, 0,0,0,1);
    ed_fm_set_current_state_body_axis(0,0,0, 5.0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0,0, 0,0);
    for (int i = 0; i < 30; ++i) ed_fm_simulate(dt); // 0.18 s at 5 m/s, wheel radius 0.2815 m -> 0.509 rev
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
    ok &= check(std::fabs(rw_phase - 0.509f) < 0.01f && dmg_triggered && dmg_repaired,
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

    // -------------------------------------------------------------------------
    // Test 10: Structural breakup — torn wing, missing tail, tank leak, repair
    // -------------------------------------------------------------------------
    auto fly = [&](double al, double be, int n) {
        ed_fm_set_atmosphere(0.0, 288.15, 340.29, 1.225, 101325.0, 0, 0, 0);
        ed_fm_set_current_state(0,0,0, 100.0,0,0, 0,500,0, 0,0,0, 0,0,0, 0,0,0,1);
        ed_fm_set_current_state_body_axis(0,0,0, 100.0,-100.0*std::tan(al),100.0*std::sin(be), 0,0,0, 0,0,0, 0,0,0, 0,0,0, al,be);
        for (int i = 0; i < n; ++i) ed_fm_simulate(dt);
    };
    struct Out { double fx, fy, fz, mx, my, mz; };
    auto sample = [&](int a, int b, double pitch, double roll, double yaw, double al = 0.06, double be = 0.0) {
        ed_fm_hot_start_in_air();
        ed_fm_set_command(2001, (float)pitch); ed_fm_set_command(2002, (float)roll); ed_fm_set_command(2003, (float)yaw);
        if (a >= 0) ed_fm_on_damage(a, 0.0);
        if (b >= 0) ed_fm_on_damage(b, 0.0);
        fly(al, be, 60);
        Out o; double px, py, pz;
        ed_fm_add_local_force(o.fx, o.fy, o.fz, px, py, pz);
        ed_fm_add_local_moment(o.mx, o.my, o.mz);
        return o;
    };
    const Out cl = sample(-1, -1, 0, 0, 0);
    const Out wl = sample(35, -1, 0, 0, 0), wr = sample(36, -1, 0, 0, 0), wo = sample(23, -1, 0, 0, 0), wb = sample(35, 36, 0, 0, 0);
    const double ail = std::fabs(sample(35, -1, 0, 1.0, 0).mx - sample(35, -1, 0, -1.0, 0).mx) * 0.5;
    std::printf("Test 10 clean Fy=%.0f Mx=%.0f | L wing off Fy=%.0f%% Mx=%.0f | R off Mx=%.0f | L tip off Fy=%.0f%% Mx=%.0f | both off Fy=%.0f%% | aileron left=%.0f Nm\n",
                cl.fy, cl.mx, 100*wl.fy/cl.fy, wl.mx, wr.mx, 100*wo.fy/cl.fy, wo.mx, 100*wb.fy/cl.fy, ail);
    ok &= check(std::fabs(wl.fy/cl.fy - 0.5) < 0.02 && wl.mx < -20000.0 && wr.mx > 20000.0
                && std::fabs((wl.mx - cl.mx) + (wr.mx - cl.mx)) < 1.0 && wo.mx < -1000.0 && wo.mx > 0.5 * wl.mx
                && std::fabs(wb.fy/cl.fy) < 0.02 && std::fabs(wb.mx - cl.mx) < 1.0,
                "Torn wing halves the lift and rolls towards the missing side, symmetric L/R");

    const double yc = cl.my, yo = wo.my - yc, yl = wl.my - yc, yr = wr.my - yc;
    std::printf("        yaw: L tip off %.0f (nose left) | L wing off %.0f, R wing off %.0f (towards the surviving wing)\n", yo, yl, yr);
    ok &= check(yo > 0.0 && yl < 0.0 && yr > 0.0, "Damage yaw has the right direction");

    // To keep 1 g on one wing the lift coefficient must double -> roll moment beats the aileron that is left
    const double need = std::fabs(wl.mx - cl.mx) * (3900.0 * 9.81 / wl.fy);
    auto ctl = [&](int a, int b, int ax) { // control power left about one axis
        Out p = sample(a, b, ax == 0, ax == 1, ax == 2), n = sample(a, b, -(ax == 0), -(ax == 1), -(ax == 2));
        return std::fabs(ax == 0 ? p.mz - n.mz : ax == 1 ? p.mx - n.mx : p.my - n.my);
    };
    const double e0 = ctl(51, 52, 0), e1 = ctl(51, -1, 0), e2 = ctl(-1, -1, 0), a0 = ctl(25, 26, 1), a1 = ctl(25, -1, 1), a2 = ctl(-1, -1, 1), r0 = ctl(53, -1, 2), r2 = ctl(-1, -1, 2);
    std::printf("        level flight on one wing needs %.0f Nm, aileron gives %.0f | control left with both/one lost: elev %.2f/%.2f ail %.2f/%.2f rud %.2f\n",
                need, ail, e0/e2, e1/e2, a0/a2, a1/a2, r0/r2);
    ok &= check(need > ail && e0 < 1e-6*e2 && a0 < 1e-6*a2 && r0 < 1e-6*r2 && std::fabs(e1/e2 - 0.5) < 0.02 && std::fabs(a1/a2 - 0.5) < 0.02,
                "One-wing level flight is not holdable; destroyed surfaces keep zero authority");

    const double cma0 = sample(-1,-1,0,0,0,0.10).mz - sample(-1,-1,0,0,0,0.02).mz, cma1 = sample(55,-1,0,0,0,0.10).mz - sample(55,-1,0,0,0,0.02).mz;
    const double cnb0 = sample(-1,-1,0,0,0,0.06,0.1).my - sample(-1,-1,0,0,0,0.06,-0.1).my, cnb1 = sample(43,-1,0,0,0,0.06,0.1).my - sample(43,-1,0,0,0,0.06,-0.1).my;
    std::printf("        dMz(alpha): intact %.0f tail off %.0f | dMy(beta): intact %.0f fin off %.0f\n", cma0, cma1, cnb0, cnb1);
    ok &= check(cma0 < 0 && cma1 > 0 && cnb0 * cnb1 < 0, "Losing tail / fin makes pitch / yaw statically unstable");

    auto drained = [&](int cell, double v, bool unlimited, bool immortal, double secs) {
        ed_fm_hot_start_in_air(); ed_fm_unlimited_fuel(unlimited); ed_fm_set_immortal(immortal);
        ed_fm_set_internal_fuel(480.0);
        if (cell >= 0) ed_fm_on_damage(cell, v);
        fly(0.06, 0.0, (int)(secs / dt));
        const double f = 480.0 - ed_fm_get_internal_fuel();
        ed_fm_unlimited_fuel(false); ed_fm_set_immortal(false);
        return f;
    };
    const double f0 = drained(-1, 1, false, false, 60), f1 = drained(61, 0.0, false, false, 60) - f0, f2 = drained(62, 0.5, false, false, 60) - f0,
                 f3 = drained(61, 0.0, false, false, 300) - drained(-1, 1, false, false, 300), f4 = drained(61, 0.0, true, false, 60), f5 = drained(61, 0.0, false, true, 60) - f0;
    ed_fm_hot_start_in_air(); for (int c : {23,24,25,26,29,30,35,36,37,38,43,47,48,51,52,53,55,61,62}) ed_fm_on_damage(c, 0.0);
    const bool need_rep = ed_fm_need_to_be_repaired(); ed_fm_repair(); const bool rep = !ed_fm_need_to_be_repaired();
    ed_fm_set_command(2001, 0.0f); ed_fm_set_command(2002, 0.0f); ed_fm_set_command(2003, 0.0f); fly(0.06, 0.0, 60);
    double rfx, rfy, rfz, rpx, rpy, rpz; ed_fm_add_local_force(rfx, rfy, rfz, rpx, rpy, rpz);
    std::printf("        leak kg/min: destroyed %.0f, half %.0f, after 5 min %.0f (cap 240), unlimited %.0f, immortal %.0f | repair dmg=%d ok=%d Fy=%.0f\n", f1, f2, f3, f4, f5, need_rep, rep, rfy);
    ok &= check(std::fabs(f1 - 150) < 5 && std::fabs(f2 - 75) < 5 && f3 > 200 && f3 < 241 && f4 < 1e-6 && std::fabs(f5) < 1e-6
                && need_rep && rep && std::fabs(rfy - cl.fy) < 0.02 * cl.fy, "Tank leak is bounded and respects unlimited fuel / immortal; repair restores everything");

    // -------------------------------------------------------------------------
    // TEST: Stall and high-alpha drag (EMB-314 flight test, Flight International, March 2002)
    // -------------------------------------------------------------------------
    {
        auto polar = [&](double alpha_deg, double flaps, double& cl, double& cd, double& shake) {
            ed_fm_hot_start_in_air();
            ed_fm_set_atmosphere(3000.0, 268.65, 328.6, 0.9093, 70121.0, 0, 0, 0);
            ed_fm_set_surface(0.0, 0.0, 0, 0, 1, 0);
            ed_fm_set_current_mass_state(3900.0, -0.4697, -0.552, 0.0, 5800.0, 14500.0, 11500.0);
            S.flaps_pos = S.flaps_target = flaps;
            const double a = alpha_deg * DEG2RAD, spd = 80.0;
            ed_fm_set_current_state(0,0,0, spd,0,0, 0,3000,0, 0,0,0, 0,0,0, 0,0,0,1);
            ed_fm_set_current_state_body_axis(0,0,0, spd*std::cos(a),-spd*std::sin(a),0, 0,0,0, 0,0,0, 0,0,0, 0,a,0, 0,0);
            ed_fm_simulate(dt);
            cl = S.last_cl; cd = S.last_cd; shake = S.shake_amp;
        };
        double cl = 0, cd = 0, sh = 0, prev = 0, clmax = 0, clmax_ldg = 0, sh10 = 0, sh14 = 0;
        bool drag_rises = true;
        for (double a = 0.0; a <= 40.0; a += 0.25) {
            polar(a, 0.0, cl, cd, sh);
            if (cd <= prev) drag_rises = false;
            prev = cd;
            clmax = std::max(clmax, cl);
            if (a == 10.0) sh10 = sh;
            if (a == 14.0) sh14 = sh;
            polar(a, 1.0, cl, cd, sh);
            clmax_ldg = std::max(clmax_ldg, cl);
        }
        std::printf("Stall: CLmax clean=%.2f landing=%.2f | shake 10deg=%.3f 14deg=%.3f\n", clmax, clmax_ldg, sh10, sh14);
        ok &= check(drag_rises, "Drag keeps rising with alpha through the stall (no cheap full-stick turns)");
        ok &= check(clmax > 1.38 && clmax < 1.50 && clmax_ldg > 1.65 && clmax_ldg < 1.82,
                    "Maximum lift matches the EMB-314 flight test (94 kt clean, ~84 kt landing)");
        ok &= check(sh14 > sh10 + 0.02, "Buffet warns before and at the stall");
    }

    // -------------------------------------------------------------------------
    // TEST: Propeller ground strike (Issue #27)
    // -------------------------------------------------------------------------
    {
        // h = height of the reported position above the ground, pitch in degrees (nose up +)
        auto roll_on = [&](double h, double pitch_deg, double spd, double thr, bool wheels, double secs, double ground = 500.0, double slope_deg = 0.0) {
            const double a = pitch_deg * DEG2RAD;
            S.throttle_cmd = thr;
            S.wow_nose = S.wow_left = S.wow_right = wheels;
            S.gear_pos = S.gear_target = wheels ? 1.0 : S.gear_pos;
            for (int i = 0; i < (int)(secs / dt); ++i) {
                ed_fm_set_atmosphere(ground, 284.9, 338.0, 1.167, 95461.0, 0, 0, 0);
                ed_fm_set_surface(ground, ground, 0, -std::sin(slope_deg*DEG2RAD), std::cos(slope_deg*DEG2RAD), 0);
                ed_fm_set_current_mass_state(3900.0, -0.4697, -0.552, 0.0, 5800.0, 14500.0, 11500.0);
                ed_fm_set_current_state(0,0,0, spd,0,0, 0,ground + h,0, 0,0,0, 0,0,0, 0,0,0,1);
                ed_fm_set_current_state_body_axis(0,0,0, spd*std::cos(a),-spd*std::sin(a),0, 0,0,0, 0,0,0, 0,0,0, 0,a,0, 0,0);
                ed_fm_simulate(dt);
            }
        };
        const double org = 2.06, cg = 2.06 - 0.552; // static height seen as model origin / as CG

        ed_fm_hot_start(); roll_on(org, 0.0, 5.0, 0.3, true, 5.0);
        const double tip_org = S.prop_tip_h; roll_on(org - 0.10, -3.0, 40.0, 1.0, true, 5.0); // hard landing, nose low
        const double tip_low = S.prop_tip_h; const bool safe_org = (S.prop_health == 1.0 && S.engine_running);
        ed_fm_hot_start(); roll_on(cg, 0.0, 5.0, 0.3, true, 5.0);
        const double tip_cg = S.prop_tip_h; const bool safe_cg = (S.prop_health == 1.0 && S.engine_running);
        ed_fm_hot_start_in_air(); S.gear_pos = S.gear_target = 1.0; roll_on(cg + 0.1, 0.0, 45.0, 0.1, false, 3.0); // air start, before touchdown
        const bool safe_air = (S.prop_health == 1.0);
        ed_fm_hot_start(); S.immortal = false; roll_on(-3.5, 0.0, 0.0, 0.0, true, 3.0);                             // odd surface above the aircraft
        const bool safe_roof = (S.prop_health == 1.0 && S.engine_running);
        ed_fm_hot_start(); roll_on(org, 6.0, 10.0, 0.3, true, 3.0, 500.0, 6.0); roll_on(org, -6.0, 10.0, 0.3, true, 3.0, 500.0, -6.0); // 10% up and down
        const bool safe_slope = (S.prop_health == 1.0 && std::fabs(S.prop_tip_h - tip_org) < 0.05);
        std::printf("Prop strike: tip height origin=%.2f CG=%.2f nose-low landing=%.2f m\n", tip_org, tip_cg, tip_low);
        ok &= check(safe_org && safe_cg && safe_air && safe_roof && safe_slope && std::fabs(tip_org - tip_cg) < 0.03 && tip_low > 0.05,
                    "Propeller survives taxi, a hard nose-low landing, slopes and odd surfaces");

        ed_fm_hot_start_in_air(); roll_on(20.0, 0.0, 60.0, 0.6, false, 5.0);
        const double t0 = S.thrust_n; roll_on(1.72 - 0.05, 0.0, 60.0, 0.6, false, 0.08); // 5 cm brush, 0.08 s
        roll_on(20.0, 0.0, 60.0, 0.6, false, 3.0);
        const double brush = S.prop_health, tb = S.thrust_n, shake_b = S.shake_amp; const bool run_b = S.engine_running;
        ok &= check(brush > 0.4 && brush < 0.95 && run_b && tb < 0.95 * t0 && tb > 0.3 * t0 && shake_b > 0.02,
                    "Light brush bends the blades: less thrust and vibration, engine still runs");

        ed_fm_hot_start_in_air(); roll_on(20.0, 0.0, 60.0, 0.6, false, 5.0); roll_on(1.2, 0.0, 55.0, 0.6, false, 0.1);
        const double shake_h = S.shake_amp; roll_on(1.2, 0.0, 40.0, 0.6, false, 3.0);
        const bool dead = !S.engine_running && S.prop_health == 0.0 && S.np_rpm < 10.0 && S.thrust_n < 0.0 && S.torque_rel < 0.01;
        ed_fm_set_command(CMD_ENGINES_START, 1.0f); roll_on(1.2, 0.0, 0.0, 0.0, false, 5.0);
        const bool no_restart = !S.engine_running && S.ng_rel < 0.35, need = ed_fm_need_to_be_repaired();
        ed_fm_repair(); const bool rep = !ed_fm_need_to_be_repaired() && ed_fm_get_param(ED_FM_PROPELLER_1_INTEGRITY_FACTOR) == 1.0;
        std::printf("Prop strike: brush health=%.2f thrust %.0f -> %.0f N | belly shake=%.2f dead=%d no_restart=%d repaired=%d\n",
                    brush, t0, tb, shake_h, dead, no_restart, rep);
        ok &= check(dead && no_restart && need && rep && shake_h > 0.3, "Belly landing breaks the propeller and stops the engine until repaired");

        ed_fm_hot_start_in_air(); ed_fm_set_immortal(true); roll_on(20.0, 0.0, 60.0, 0.6, false, 2.0); roll_on(1.2, 0.0, 55.0, 0.6, false, 2.0);
        ok &= check(S.prop_health == 1.0 && S.engine_running, "Immortal mode ignores propeller strikes");
        ed_fm_set_immortal(false);
    }

    // -------------------------------------------------------------------------
    // Propeller feathering (visual pitch only)
    // -------------------------------------------------------------------------
    {
        auto pitch = [] { return ed_fm_get_param(ED_FM_PROPELLER_1_PITCH) * 57.29577951; };
        double step = 0.0;
        auto run = [&](double sec) {
            for (int i = 0; i < static_cast<int>(sec / dt); ++i) {
                const double p0 = pitch(); ed_fm_simulate(dt); step = std::max(step, std::fabs(pitch() - p0));
            }
        };
        ed_fm_cold_start(); ed_fm_simulate(dt);
        const double parked = pitch();
        ed_fm_hot_start(); run(3.0);
        const double idle = pitch();
        step = 0.0;
        S.engine_running = false; S.engine_starting = false; run(5.1);
        const double stopping = pitch(), np_stopping = S.np_rpm;
        double t_stop = 5.1;
        while (S.ng_rel > 0.03) { run(dt * 1.5); t_stop += dt; }
        const double np_at_3 = S.np_rpm;
        ok &= check(std::fabs(ed_fm_get_param(ED_FM_ENGINE_1_RELATED_RPM) * 2000.0 - S.np_rpm) < 1e-6, "Blur value sent to DCS is the propeller speed");
        while (S.np_rpm > 0.0 && t_stop < 60.0) { run(dt * 1.5); t_stop += dt; }
        const double stopped = pitch();
        S.engine_starting = true;
        double np_first_unfeather = -1.0;
        for (int i = 0; i < 10000 && np_first_unfeather < 0.0; ++i) { run(dt * 1.5); if (pitch() < 79.0) np_first_unfeather = S.np_rpm; }
        run(10.0);
        const double restarted = pitch();
        std::printf("Shutdown: Np %.0f RPM at 3%% Ng, stopped %.0f s after cutoff\n", np_at_3, t_stop);
        ok &= check(np_at_3 > 80.0 && np_at_3 < 120.0 && t_stop > 22.0 && t_stop < 35.0,
                    "Propeller coasts down slowly after shutdown to a full stop");
        std::printf("Feather: parked=%.1f idle=%.1f after 5 s=%.1f (Np %.0f) stopped=%.1f unfeathers at Np %.0f restarted=%.1f max step=%.3f deg\n",
                    parked, idle, stopping, np_stopping, stopped, np_first_unfeather, restarted, step);
        ok &= check(std::fabs(parked - 80.0) < 0.1 && std::fabs(idle - 23.0) < 1.0 && std::fabs(stopping - 80.0) < 0.1 &&
                    np_stopping > 200.0 && std::fabs(stopped - 80.0) < 0.1 && np_first_unfeather > 200.0 && std::fabs(restarted - 23.0) < 1.0 && step < 0.5,
                    "Propeller feathers at shutdown while still turning and unfeathers after start, without jumps");
    }

    // Self-centering stick throttle: moves while held, keeps its place when released
    {
        ed_fm_cold_start(); ed_fm_simulate(0.006);
        auto hold = [&](float v, double sec) { ed_fm_set_command(CMD_AXIS_THROTTLE_RATE, v); for (int i = 0; i < static_cast<int>(sec / 0.006); ++i) ed_fm_simulate(0.006); };
        const double t0 = S.throttle_cmd; hold(-1.0f, 1.0);
        const double up = S.throttle_cmd; hold(0.0f, 1.0);
        const double kept = S.throttle_cmd; hold(0.5f, 1.0);
        const double down = S.throttle_cmd; hold(-1.0f, 5.0);
        const double full = S.throttle_cmd; hold(1.0f, 5.0);
        std::printf("Stick throttle: %.2f up %.2f kept %.2f half down %.2f full %.2f idle %.2f\n", t0, up, kept, down, full, S.throttle_cmd);
        ok &= check(t0 == 0.0 && std::fabs(up - 0.45) < 0.01 && kept == up && std::fabs(up - down - 0.225) < 0.01 && full == 1.0 && S.throttle_cmd == 0.0,
                    "Stick throttle moves while held and stays where it is released");
        hold(0.0f, 0.1);
    }

    // Drawn strut: no buzz when parked, still follows a landing, zero in the air
    {
        static float a[200] = {};
        a[1] = a[4] = a[6] = 0.33f; ed_fm_set_draw_args_v2(a, 200);
        const bool untouched = (strut_raw[2] >= 0.0f) || a[4] == 0.33f; // no suspension data yet: keep the DCS value
        auto strut = [&](int leg, double c) { ed_fm_suspension_info f = {}; f.struct_compression = c; ed_fm_suspension_feedback(leg, &f); ed_fm_set_draw_args_v2(a, 200); };
        const double buzz[4] = {0.4291, 0.4468, 0.4466, 0.4199};
        float lo = 1.0f, hi = 0.0f;
        for (int i = 0; i < 400; ++i) { strut(2, buzz[i % 4]); if (i > 20) { lo = std::min(lo, a[4]); hi = std::max(hi, a[4]); } }
        strut(0, 0.20); strut(1, 0.40);
        const bool legs = std::fabs(a[1] - 0.20f) < 0.017f && std::fabs(a[6] - 0.40f) < 0.017f && a[4] == hi;
        strut(2, 0.60); const float hit = a[4];
        strut(2, 0.0);
        std::printf("Drawn strut: parked %.4f..%.4f, hit 0.60 -> %.3f, air %.3f\n", lo, hi, hit, a[4]);
        ok &= check(untouched && legs && hi - lo < 1e-6f && std::fabs(hit - 0.60f) < 0.017f && a[4] == 0.0f, "Drawn strut is steady when parked and follows the landing");
    }

    // Propeller drag: idle, feathered and broken all slow the aircraft
    {
        ed_fm_hot_start_in_air(); ed_fm_repair(); ed_fm_unlimited_fuel(true);
        ed_fm_set_atmosphere(300.0, 286.2, 339.1, 1.19, 97773.0, 0, 0, 0); ed_fm_set_surface(-3000, -3000, 0, 0, 1, 0);
        ed_fm_set_current_state(0, 0, 0, 100, 0, 0, 0, 300, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1);
        ed_fm_set_current_state_body_axis(0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        S.throttle_cmd = 0.0;
        auto area = [&]() { for (int i = 0; i < 5000; ++i) ed_fm_simulate(0.006); return -S.thrust_n / (0.5 * S.rho * 100.0 * 100.0); };
        const double idle = area();
        S.engine_running = false; S.engine_starting = false; const double feathered = area();
        S.prop_health = 0.0; const double broken = area();
        std::printf("Propeller drag area: idle %.2f feathered %.2f broken %.2f m2\n", idle, feathered, broken);
        ok &= check(std::fabs(idle - DQ_PROP_IDLE) < 0.03 && std::fabs(feathered - DQ_PROP_FEATH) < 0.01 && std::fabs(broken - DQ_PROP_BROKEN) < 0.01 && broken > feathered,
                    "Idle, feathered and broken propellers cause drag");
        ed_fm_repair();
    }

    // Knife edge: top rudder at a steady sideslip carries the weight at 250 kt but not at 170 kt
    {
        ed_fm_hot_start_in_air(); ed_fm_repair(); ed_fm_unlimited_fuel(true);
        ed_fm_set_atmosphere(300.0, 286.2, 339.1, 1.19, 97773.0, 0, 0, 0); ed_fm_set_surface(-3000, -3000, 0, 0, 1, 0);
        ed_fm_set_current_mass_state(3900, -0.4697, -0.552, 0, 5800, 14500, 11500);
        auto side = [&](double kt) { // left bank, right (top) rudder: +Z is up. Returns lift/weight at the sideslip where yaw balances
            const double v = kt / MPS2KT; S.axis_rudder = 1.0; S.throttle_cmd = 1.0; double lo = 0.0, hi = 30.0 * DEG2RAD;
            for (int k = 0; k < 30; ++k) { const double b = 0.5 * (lo + hi);
                ed_fm_set_current_state_body_axis(0, 0, 0, v * std::cos(b), 0, -v * std::sin(b), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
                for (int i = 0; i < 400; ++i) ed_fm_simulate(0.006);
                if (S.moment_body.y < 0.0) lo = b; else hi = b; }
            return (S.force_body.z * std::cos(lo) + S.force_body.x * std::sin(lo)) / (3900.0 * 9.80665); };
        const double fast = side(250.0), slow = side(170.0);
        std::printf("Knife edge: side lift / weight %.2f at 250 kt, %.2f at 170 kt\n", fast, slow);
        ok &= check(fast > 0.95 && fast < 1.35 && slow < 0.85, "Full top rudder holds knife edge at 250 kt but not at 170 kt");
        S.axis_rudder = 0.0; ed_fm_repair();
    }

    // ALT alone leaves the roll axis to the pilot; HDG, NAV and RP still command it
    {
        auto roll_cmd = [&](int cmd, bool lat, double bank_deg) {
            ed_fm_hot_start_in_air(); ed_fm_repair();
            ed_fm_set_atmosphere(1500.0, 278.4, 334.5, 1.06, 84556.0, 0, 0, 0); ed_fm_set_surface(0, 0, 0, 0, 1, 0);
            ed_fm_set_current_state(0, 0, 0, 110, 0, 0, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1);
            ed_fm_set_current_state_body_axis(0, 0, 0, 110, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
            ed_fm_set_command(cmd, 1.0f);
            ed_fm_set_current_state_body_axis(0, 0, 0, 110, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, bank_deg * DEG2RAD, 0, 0);
            S.ap_lat_active = lat; S.ap_lat_bank_deg = 0.0;
            for (int i = 0; i < 300; ++i) ed_fm_simulate(0.006);
            const double r = S.ap_roll_cmd_filt; S.ap_lat_active = false; ed_fm_set_command(408, 1.0f); return r; };
        const double alt = roll_cmd(389, false, 20.0), alt_hdg = roll_cmd(389, true, 20.0), rp = roll_cmd(386, false, 20.0);
        std::printf("Autopilot roll command at 20 deg bank: ALT %.3f, ALT+HDG %.3f, RP %.3f\n", alt, alt_hdg, rp);
        ok &= check(alt == 0.0 && alt_hdg < -0.2 && rp < -0.2, "ALT alone leaves the heading free; lateral modes and RP still steer");
        ed_fm_repair();
    }

    for (int leg = 0; leg < 3; ++leg) { ed_fm_suspension_info f = {}; ed_fm_suspension_feedback(leg, &f); } // off the ground

    // Wing torn off by G: only above the break value, for long enough, on the loaded side
    {
        static float args[300];
        auto pull = [&](double g, double stores, double roll, double secs, bool immortal = false) {
            ed_fm_hot_start_in_air(); ed_fm_repair(); ed_fm_unlimited_fuel(true); ed_fm_set_immortal(immortal);
            ed_fm_set_atmosphere(300.0, 286.2, 339.1, 1.19, 97773.0, 0, 0, 0); ed_fm_set_surface(-3000, -3000, 0, 0, 1, 0);
            const double m = 3356.0 + S.internal_fuel + stores, v = 330.0 / MPS2KT;
            ed_fm_set_external_fuel(0, stores, 0, 0, 0);
            ed_fm_set_current_mass_state(m, -0.4697, -0.552, 0, 5800, 14500, 11500);
            ed_fm_set_command(2002, (float)roll);
            double a = 0.0;
            for (double t = 0; t < secs; t += 0.006) {
                ed_fm_set_current_state_body_axis(0, 0, 0, v * std::cos(a), -v * std::sin(a), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, a, 0);
                ed_fm_simulate(0.006);
                if (!S.wing_damaged) a = clamp(a + 0.004 * (g - S.g_load), -0.3, 0.3);
            }
            ed_fm_set_draw_args_v2(args, 300);
            const int torn = S.torn_wing;
            std::printf("        ask %.1f G, stores %.0f kg, stick %+.1f: %.2f G, torn wing %d\n", g, stores, roll, S.g_load, torn);
            ed_fm_set_command(2002, 0.0f); ed_fm_set_immortal(false); ed_fm_set_external_fuel(0, 0, 0, 0, 0);
            return torn; };
        ok &= check(pull(9.0, 0, 0, 5) == -1 && args[225] == 0.0f && pull(9.8, 0, 1, 5) == 0 && args[225] == 1.0f && args[215] == 0.0f
                    && pull(9.8, 0, -1, 5) == 1 && args[215] == 1.0f && args[225] == 0.0f && pull(-5.2, 0, 1, 5) == 1 && pull(-4.4, 0, 1, 5) == -1,
                    "Wing tears off above the break G only, on the loaded side");
        ok &= check(pull(6.8, 400, 1, 5) == -1 && pull(7.8, 400, 1, 5) == 0, "With heavy stores the wing breaks at a lower G");
        ok &= check(pull(9.8, 0, 1, 5, true) == -1, "Immortal keeps the wing");
        ed_fm_repair(); ed_fm_set_draw_args_v2(args, 300);
        ok &= check(args[225] == 0.0f && args[215] == 0.0f && !ed_fm_need_to_be_repaired(), "Repair gives the wing back");
    }

    // Broken propeller: stops quickly, then the bent blades replace the parked ones; repair brings them back
    {
        static float args[500]; ed_fm_hot_start_in_air(); ed_fm_repair();
        ed_fm_set_draw_args_v2(args, 500); const bool healthy = args[450] == 0.0f;
        S.prop_health = 0.0; ed_fm_simulate(0.006); ed_fm_set_draw_args_v2(args, 500); const bool turning = args[450] == 0.0f && S.np_rpm > 100.0;
        double t = 0; while (S.np_rpm >= 0.25 && t < 10) { ed_fm_simulate(0.006); t += 0.006; }
        ed_fm_set_draw_args_v2(args, 500); const bool bent = args[450] == 1.0f;
        ed_fm_repair(); ed_fm_set_draw_args_v2(args, 500);
        std::printf("        propeller stopped in %.1f s\n", t);
        ok &= check(healthy && turning && bent && t < 2.0 && args[450] == 0.0f, "Broken propeller stops and shows the bent blades until repair");
    }

    // Cockpit alarms: stall before full separation, speed only above the limit
    {
        auto fly = [&](double kt, double alpha_deg) {
            ed_fm_hot_start_in_air(); ed_fm_repair(); ed_fm_unlimited_fuel(true);
            ed_fm_set_atmosphere(300.0, 286.2, 339.1, 1.19, 97773.0, 0, 0, 0); ed_fm_set_surface(-3000, -3000, 0, 0, 1, 0);
            ed_fm_set_current_mass_state(3900, -0.4697, -0.552, 0, 5800, 14500, 11500);
            const double v = kt / MPS2KT, a = alpha_deg * DEG2RAD;
            ed_fm_set_current_state_body_axis(0, 0, 0, v * std::cos(a), -v * std::sin(a), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, a, 0);
            ed_fm_simulate(0.006); };
        fly(220, 2.0);  const bool quiet = !S.stall_warn && !S.over_g_warn && !S.overspeed_warn;
        fly(100, 13.0); const bool stall = S.stall_warn && !S.over_g_warn && !S.overspeed_warn;
        fly(355, 0.5);  const bool speed = S.overspeed_warn && !S.stall_warn;
        fly(300, 13.0); const bool g = S.over_g_warn;
        ok &= check(quiet && stall && speed && g, "Stall, speed and over-G alarms fire only at their limits");
        ed_fm_repair();
    }

    // Planned failures and the fuel transfer switch
    {
        ed_fm_hot_start_in_air(); ed_fm_repair(); ed_fm_unlimited_fuel(false);
        ed_fm_set_current_state_body_axis(0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        ed_fm_set_internal_fuel(400.0); ed_fm_set_external_fuel(2, 200.0, 0, 0, 0);
        auto run = [&](int n) { for (int i = 0; i < n; ++i) ed_fm_simulate(0.006); };
        S.fuel_xfr_off = true;  run(1000); const bool held = S.external_fuel[2] == 200.0 && S.internal_fuel < 400.0;
        const double left = S.internal_fuel;
        S.fuel_xfr_off = false; run(1000); const bool used = S.external_fuel[2] < 200.0 && S.internal_fuel == left;
        ok &= check(held && used, "Fuel transfer switch keeps or uses the external fuel");
        ed_fm_set_external_fuel(2, 0.0, 0, 0, 0);

        ed_fm_on_planned_failure("hydro"); ed_fm_set_command(CMD_AIRBRAKE_ON, 1.0f); ed_fm_set_command(CMD_GEAR_DOWN, 1.0f);
        run(1700); const bool hyd = S.airbrake_pos < 0.01 && S.gear_pos > 0.99;
        ed_fm_set_command(CMD_GEAR_UP, 1.0f); run(500); const bool stays = S.gear_pos > 0.99;
        ed_fm_on_planned_failure("l_engine"); run(10); const bool eng = !S.engine_running && !S.eng_fire;
        const bool need = ed_fm_need_to_be_repaired(); ed_fm_repair();
        ok &= check(hyd && stays && eng && need && !S.fail_hyd && !ed_fm_need_to_be_repaired(), "Planned hydraulic and engine failures, and repair");
    }

    return ok ? 0 : 1;
}
