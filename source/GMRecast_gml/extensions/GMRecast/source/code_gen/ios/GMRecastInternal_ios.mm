// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRecastInternal_ios.h"
#import "native/GMRecastInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMRecastInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRecastInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__recast_get_version
{
    return __EXT_NATIVE__recast_get_version();
}
- (double)__EXT_NATIVE__recast_last_error_code
{
    return __EXT_NATIVE__recast_last_error_code();
}
- (char*)__EXT_NATIVE__recast_last_error
{
    return __EXT_NATIVE__recast_last_error();
}
- (double)__EXT_NATIVE__recast_is_valid:(double)handle
{
    return __EXT_NATIVE__recast_is_valid(handle);
}
- (double)__EXT_NATIVE__recast_destroy_all
{
    return __EXT_NATIVE__recast_destroy_all();
}
- (double)__EXT_NATIVE__recast_set_seed:(double)seed
{
    return __EXT_NATIVE__recast_set_seed(seed);
}
- (double)__EXT_NATIVE__recast_geom_create
{
    return __EXT_NATIVE__recast_geom_create();
}
- (double)__EXT_NATIVE__recast_geom_destroy:(double)geom
{
    return __EXT_NATIVE__recast_geom_destroy(geom);
}
- (double)__EXT_NATIVE__recast_geom_clear:(double)geom
{
    return __EXT_NATIVE__recast_geom_clear(geom);
}
- (double)__EXT_NATIVE__recast_geom_set_axes:(double)geom arg1:(double)axes
{
    return __EXT_NATIVE__recast_geom_set_axes(geom, axes);
}
- (double)__EXT_NATIVE__recast_geom_set_transform:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_geom_set_transform(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_geom_reset_transform:(double)geom
{
    return __EXT_NATIVE__recast_geom_reset_transform(geom);
}
- (double)__EXT_NATIVE__recast_geom_add_triangles:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_geom_add_triangles(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_geom_add_triangles_2d:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_geom_add_triangles_2d(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_geom_add_indexed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_geom_add_indexed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_geom_add_box:(double)geom arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)area
{
    return __EXT_NATIVE__recast_geom_add_box(geom, x1, y1, z1, x2, y2, z2, area);
}
- (double)__EXT_NATIVE__recast_geom_add_rect:(double)geom arg1:(double)a1 arg2:(double)b1 arg3:(double)a2 arg4:(double)b2 arg5:(double)height arg6:(double)area
{
    return __EXT_NATIVE__recast_geom_add_rect(geom, a1, b1, a2, b2, height, area);
}
- (double)__EXT_NATIVE__recast_geom_add_area_box:(double)geom arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)area
{
    return __EXT_NATIVE__recast_geom_add_area_box(geom, x1, y1, z1, x2, y2, z2, area);
}
- (double)__EXT_NATIVE__recast_geom_add_area_polygon:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_geom_add_area_polygon(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_geom_add_link:(double)geom arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)radius arg8:(double)bidirectional arg9:(double)area arg10:(double)flags
{
    return __EXT_NATIVE__recast_geom_add_link(geom, x1, y1, z1, x2, y2, z2, radius, bidirectional, area, flags);
}
- (double)__EXT_NATIVE__recast_geom_remove:(double)geom arg1:(double)part
{
    return __EXT_NATIVE__recast_geom_remove(geom, part);
}
- (double)__EXT_NATIVE__recast_geom_set_enabled:(double)geom arg1:(double)part arg2:(double)enabled
{
    return __EXT_NATIVE__recast_geom_set_enabled(geom, part, enabled);
}
- (double)__EXT_NATIVE__recast_geom_set_area_flags:(double)geom arg1:(double)area arg2:(double)flags
{
    return __EXT_NATIVE__recast_geom_set_area_flags(geom, area, flags);
}
- (double)__EXT_NATIVE__recast_geom_get_info:(double)geom arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_geom_get_info(geom, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_navmesh_build:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_navmesh_build(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_navmesh_build_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_navmesh_build_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_navmesh_destroy:(double)navmesh
{
    return __EXT_NATIVE__recast_navmesh_destroy(navmesh);
}
- (double)__EXT_NATIVE__recast_navmesh_get_info:(double)navmesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_navmesh_get_info(navmesh, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_navmesh_rebuild_area:(double)navmesh arg1:(double)geom arg2:(double)x1 arg3:(double)y1 arg4:(double)z1 arg5:(double)x2 arg6:(double)y2 arg7:(double)z2
{
    return __EXT_NATIVE__recast_navmesh_rebuild_area(navmesh, geom, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__recast_navmesh_rebuild_tile:(double)navmesh arg1:(double)geom arg2:(double)tx arg3:(double)ty
{
    return __EXT_NATIVE__recast_navmesh_rebuild_tile(navmesh, geom, tx, ty);
}
- (double)__EXT_NATIVE__recast_navmesh_remove_tile:(double)navmesh arg1:(double)tx arg2:(double)ty
{
    return __EXT_NATIVE__recast_navmesh_remove_tile(navmesh, tx, ty);
}
- (double)__EXT_NATIVE__recast_navmesh_tile_x:(double)navmesh arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__recast_navmesh_tile_x(navmesh, x, y, z);
}
- (double)__EXT_NATIVE__recast_navmesh_tile_y:(double)navmesh arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__recast_navmesh_tile_y(navmesh, x, y, z);
}
- (double)__EXT_NATIVE__recast_navmesh_update:(double)navmesh arg1:(double)dt
{
    return __EXT_NATIVE__recast_navmesh_update(navmesh, dt);
}
- (double)__EXT_NATIVE__recast_navmesh_set_query_extents:(double)navmesh arg1:(double)horizontal arg2:(double)vertical
{
    return __EXT_NATIVE__recast_navmesh_set_query_extents(navmesh, horizontal, vertical);
}
- (double)__EXT_NATIVE__recast_navmesh_set_area_flags:(double)navmesh arg1:(double)area arg2:(double)flags
{
    return __EXT_NATIVE__recast_navmesh_set_area_flags(navmesh, area, flags);
}
- (double)__EXT_NATIVE__recast_navmesh_save_size:(double)navmesh
{
    return __EXT_NATIVE__recast_navmesh_save_size(navmesh);
}
- (double)__EXT_NATIVE__recast_navmesh_save:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_navmesh_save(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_navmesh_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_navmesh_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_poly_get_flags:(double)navmesh arg1:(double)poly
{
    return __EXT_NATIVE__recast_poly_get_flags(navmesh, poly);
}
- (double)__EXT_NATIVE__recast_poly_set_flags:(double)navmesh arg1:(double)poly arg2:(double)flags
{
    return __EXT_NATIVE__recast_poly_set_flags(navmesh, poly, flags);
}
- (double)__EXT_NATIVE__recast_poly_get_area:(double)navmesh arg1:(double)poly
{
    return __EXT_NATIVE__recast_poly_get_area(navmesh, poly);
}
- (double)__EXT_NATIVE__recast_poly_set_area:(double)navmesh arg1:(double)poly arg2:(double)area
{
    return __EXT_NATIVE__recast_poly_set_area(navmesh, poly, area);
}
- (double)__EXT_NATIVE__recast_obstacle_add_cylinder:(double)navmesh arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)height
{
    return __EXT_NATIVE__recast_obstacle_add_cylinder(navmesh, x, y, z, radius, height);
}
- (double)__EXT_NATIVE__recast_obstacle_add_box:(double)navmesh arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2
{
    return __EXT_NATIVE__recast_obstacle_add_box(navmesh, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__recast_obstacle_add_oriented_box:(double)navmesh arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)half_x arg5:(double)half_y arg6:(double)half_z arg7:(double)angle
{
    return __EXT_NATIVE__recast_obstacle_add_oriented_box(navmesh, x, y, z, half_x, half_y, half_z, angle);
}
- (double)__EXT_NATIVE__recast_obstacle_remove:(double)navmesh arg1:(double)obstacle
{
    return __EXT_NATIVE__recast_obstacle_remove(navmesh, obstacle);
}
- (double)__EXT_NATIVE__recast_obstacle_remove_all:(double)navmesh
{
    return __EXT_NATIVE__recast_obstacle_remove_all(navmesh);
}
- (double)__EXT_NATIVE__recast_filter_create
{
    return __EXT_NATIVE__recast_filter_create();
}
- (double)__EXT_NATIVE__recast_filter_destroy:(double)filter
{
    return __EXT_NATIVE__recast_filter_destroy(filter);
}
- (double)__EXT_NATIVE__recast_filter_set_area_cost:(double)filter arg1:(double)area arg2:(double)cost
{
    return __EXT_NATIVE__recast_filter_set_area_cost(filter, area, cost);
}
- (double)__EXT_NATIVE__recast_filter_get_area_cost:(double)filter arg1:(double)area
{
    return __EXT_NATIVE__recast_filter_get_area_cost(filter, area);
}
- (double)__EXT_NATIVE__recast_filter_set_include_flags:(double)filter arg1:(double)flags
{
    return __EXT_NATIVE__recast_filter_set_include_flags(filter, flags);
}
- (double)__EXT_NATIVE__recast_filter_set_exclude_flags:(double)filter arg1:(double)flags
{
    return __EXT_NATIVE__recast_filter_set_exclude_flags(filter, flags);
}
- (double)__EXT_NATIVE__recast_filter_get_include_flags:(double)filter
{
    return __EXT_NATIVE__recast_filter_get_include_flags(filter);
}
- (double)__EXT_NATIVE__recast_filter_get_exclude_flags:(double)filter
{
    return __EXT_NATIVE__recast_filter_get_exclude_flags(filter);
}
- (double)__EXT_NATIVE__recast_find_nearest:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_find_nearest(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_find_path:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_find_path(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_random_point:(double)navmesh arg1:(double)filter arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_random_point(navmesh, filter, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_random_point_around:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_random_point_around(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_move_along_surface:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_move_along_surface(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_distance_to_wall:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_distance_to_wall(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_crowd_create:(double)navmesh arg1:(double)max_agents arg2:(double)max_agent_radius
{
    return __EXT_NATIVE__recast_crowd_create(navmesh, max_agents, max_agent_radius);
}
- (double)__EXT_NATIVE__recast_crowd_destroy:(double)crowd
{
    return __EXT_NATIVE__recast_crowd_destroy(crowd);
}
- (double)__EXT_NATIVE__recast_crowd_set_filter:(double)crowd arg1:(double)slot arg2:(double)filter
{
    return __EXT_NATIVE__recast_crowd_set_filter(crowd, slot, filter);
}
- (double)__EXT_NATIVE__recast_crowd_set_avoidance:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_crowd_set_avoidance(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_crowd_add_agent:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_crowd_add_agent(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_crowd_remove_agent:(double)crowd arg1:(double)agent
{
    return __EXT_NATIVE__recast_crowd_remove_agent(crowd, agent);
}
- (double)__EXT_NATIVE__recast_crowd_set_agent_params:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_crowd_set_agent_params(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_crowd_set_target:(double)crowd arg1:(double)agent arg2:(double)x arg3:(double)y arg4:(double)z
{
    return __EXT_NATIVE__recast_crowd_set_target(crowd, agent, x, y, z);
}
- (double)__EXT_NATIVE__recast_crowd_set_target_all:(double)crowd arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__recast_crowd_set_target_all(crowd, x, y, z);
}
- (double)__EXT_NATIVE__recast_crowd_set_velocity:(double)crowd arg1:(double)agent arg2:(double)vx arg3:(double)vy arg4:(double)vz
{
    return __EXT_NATIVE__recast_crowd_set_velocity(crowd, agent, vx, vy, vz);
}
- (double)__EXT_NATIVE__recast_crowd_stop:(double)crowd arg1:(double)agent
{
    return __EXT_NATIVE__recast_crowd_stop(crowd, agent);
}
- (double)__EXT_NATIVE__recast_crowd_teleport:(double)crowd arg1:(double)agent arg2:(double)x arg3:(double)y arg4:(double)z
{
    return __EXT_NATIVE__recast_crowd_teleport(crowd, agent, x, y, z);
}
- (double)__EXT_NATIVE__recast_crowd_update:(double)crowd arg1:(double)dt
{
    return __EXT_NATIVE__recast_crowd_update(crowd, dt);
}
- (double)__EXT_NATIVE__recast_crowd_get_agent:(double)crowd arg1:(double)agent arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__recast_crowd_get_agent(crowd, agent, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__recast_crowd_agent_count:(double)crowd
{
    return __EXT_NATIVE__recast_crowd_agent_count(crowd);
}
- (double)__EXT_NATIVE__recast_crowd_max_agents:(double)crowd
{
    return __EXT_NATIVE__recast_crowd_max_agents(crowd);
}
- (double)__EXT_NATIVE__recast_crowd_read_agents:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_crowd_read_agents(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_debug_build:(double)handle arg1:(double)what arg2:(double)flags
{
    return __EXT_NATIVE__recast_debug_build(handle, what, flags);
}
- (double)__EXT_NATIVE__recast_debug_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__recast_debug_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__recast_debug_set_area_color:(double)area arg1:(double)colour arg2:(double)alpha
{
    return __EXT_NATIVE__recast_debug_set_area_color(area, colour, alpha);
}
- (double)__EXT_NATIVE__GMRecast_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRecast_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRecast_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRecast_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

