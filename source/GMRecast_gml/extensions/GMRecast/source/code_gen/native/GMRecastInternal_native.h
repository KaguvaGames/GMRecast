// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class RecastError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        OutOfMemory = -3,
        BuildFailed = -4,
        NoGeometry = -5,
        NotFound = -6,
        BufferTooSmall = -7,
        InvalidData = -8,
        NotSupported = -9,
        LimitReached = -10,
        Busy = -11,
        Failed = -12
    };

    enum class RecastAxes : std::int32_t
    {
        ZDown = 0,
        ZUp = 1,
        YUp = 2
    };

    enum class RecastPartition : std::int32_t
    {
        Watershed = 0,
        Monotone = 1,
        Layers = 2
    };

    enum class RecastMeshKind : std::int32_t
    {
        Solo = 0,
        Tiled = 1,
        Obstacles = 2
    };

    enum class RecastPointFlags : std::int32_t
    {
        Start = 1,
        End = 2,
        Link = 4
    };

    enum class RecastPathOptions : std::int32_t
    {
        None = 0,
        AreaCrossings = 1,
        AllCrossings = 2
    };

    enum class RecastDebugWhat : std::int32_t
    {
        NavMeshTriangles = 0,
        NavMeshLines = 1,
        GeomTriangles = 2,
        CrowdLines = 3
    };

    enum class RecastDebugFlags : std::int32_t
    {
        Default = 0,
        ColorTiles = 1,
        NoLinks = 2,
        NoPolyEdges = 4,
        TileBorders = 8,
        NoObstacles = 16
    };

    enum class RecastAgentState : std::int32_t
    {
        Invalid = 0,
        Walking = 1,
        OffMesh = 2
    };

    enum class RecastTargetState : std::int32_t
    {
        None = 0,
        Failed = 1,
        Valid = 2,
        Requesting = 3,
        WaitingForQueue = 4,
        WaitingForPath = 5,
        Velocity = 6
    };

}


namespace gm_structs
{
    struct RecastConfig;
    struct RecastGeomInfo;
    struct RecastNavMeshInfo;
    struct RecastBuildResult;
    struct RecastPoint;
    struct RecastPathResult;
    struct RecastRaycastResult;
    struct RecastWallResult;
    struct RecastAgentParams;
    struct RecastAvoidanceParams;
    struct RecastAgent;

    struct RecastConfig
    {
        std::optional<std::int32_t> axes;
        std::optional<double> agent_radius;
        std::optional<double> agent_height;
        std::optional<double> agent_max_climb;
        std::optional<double> agent_max_slope;
        std::optional<double> cell_size;
        std::optional<double> cell_height;
        std::optional<double> region_min_size;
        std::optional<double> region_merge_size;
        std::optional<double> edge_max_len;
        std::optional<double> edge_max_error;
        std::optional<std::int32_t> verts_per_poly;
        std::optional<double> detail_sample_dist;
        std::optional<double> detail_sample_max_error;
        std::optional<std::int32_t> partition;
        std::optional<std::int32_t> tile_size;
        std::optional<bool> obstacles;
        std::optional<std::int32_t> max_obstacles;
        std::optional<std::int32_t> max_layers;
        std::optional<bool> filter_low_hanging_obstacles;
        std::optional<bool> filter_ledge_spans;
        std::optional<bool> filter_walkable_low_height_spans;
        std::optional<bool> two_sided;
        std::optional<double> bounds_min_x;
        std::optional<double> bounds_min_y;
        std::optional<double> bounds_min_z;
        std::optional<double> bounds_max_x;
        std::optional<double> bounds_max_y;
        std::optional<double> bounds_max_z;
        std::optional<std::int32_t> max_nodes;
    };

    struct RecastGeomInfo
    {
        std::int32_t error;
        std::int32_t axes;
        std::int32_t parts;
        std::int32_t triangles;
        std::int32_t vertices;
        std::int32_t volumes;
        std::int32_t links;
        double min_x;
        double min_y;
        double min_z;
        double max_x;
        double max_y;
        double max_z;
    };

    struct RecastNavMeshInfo
    {
        std::int32_t error;
        std::int32_t kind;
        std::int32_t axes;
        std::int32_t tiles;
        std::int32_t tiles_x;
        std::int32_t tiles_y;
        std::int32_t polys;
        std::int32_t verts;
        std::int32_t links;
        std::int32_t obstacles;
        std::int32_t max_obstacles;
        double cell_size;
        double cell_height;
        std::int32_t tile_size;
        double agent_radius;
        double agent_height;
        double agent_max_climb;
        double min_x;
        double min_y;
        double min_z;
        double max_x;
        double max_y;
        double max_z;
        double data_size;
        double cache_size;
        double build_ms;
        std::int32_t input_triangles;
        std::int32_t walkable_triangles;
    };

    struct RecastBuildResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::int32_t request;
        std::int32_t navmesh;
        double build_ms;
    };

    struct RecastPoint
    {
        std::int32_t error;
        bool found;
        double x;
        double y;
        double z;
        double poly;
        bool over_poly;
        std::int32_t area;
    };

    struct RecastPathResult
    {
        std::int32_t error;
        bool found;
        bool partial;
        std::int32_t count;
        std::int32_t total;
        double length;
        std::int32_t polys;
        double start_x;
        double start_y;
        double start_z;
        double end_x;
        double end_y;
        double end_z;
    };

    struct RecastRaycastResult
    {
        std::int32_t error;
        bool hit;
        double t;
        double x;
        double y;
        double z;
        double nx;
        double ny;
        double nz;
    };

    struct RecastWallResult
    {
        std::int32_t error;
        bool found;
        double distance;
        double x;
        double y;
        double z;
        double nx;
        double ny;
        double nz;
    };

    struct RecastAgentParams
    {
        std::optional<double> radius;
        std::optional<double> height;
        std::optional<double> max_speed;
        std::optional<double> max_acceleration;
        std::optional<double> collision_query_range;
        std::optional<double> path_optimization_range;
        std::optional<double> separation_weight;
        std::optional<bool> anticipate_turns;
        std::optional<bool> obstacle_avoidance;
        std::optional<bool> separation;
        std::optional<bool> optimize_visibility;
        std::optional<bool> optimize_topology;
        std::optional<std::int32_t> avoidance_quality;
        std::optional<std::int32_t> filter;
    };

    struct RecastAvoidanceParams
    {
        std::optional<double> vel_bias;
        std::optional<double> weight_desired_velocity;
        std::optional<double> weight_current_velocity;
        std::optional<double> weight_side;
        std::optional<double> weight_time_of_impact;
        std::optional<double> horizon_time;
        std::optional<std::int32_t> grid_size;
        std::optional<std::int32_t> adaptive_divisions;
        std::optional<std::int32_t> adaptive_rings;
        std::optional<std::int32_t> adaptive_depth;
    };

    struct RecastAgent
    {
        std::int32_t error;
        bool active;
        std::int32_t state;
        std::int32_t target_state;
        double x;
        double y;
        double z;
        double vx;
        double vy;
        double vz;
        double speed;
        double target_x;
        double target_y;
        double target_z;
        double remaining;
        bool partial;
        std::int32_t neighbours;
        double poly;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::RecastConfig>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastConfig& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.axes);
        gm::wire::codec::writeValue(_buf, obj.agent_radius);
        gm::wire::codec::writeValue(_buf, obj.agent_height);
        gm::wire::codec::writeValue(_buf, obj.agent_max_climb);
        gm::wire::codec::writeValue(_buf, obj.agent_max_slope);
        gm::wire::codec::writeValue(_buf, obj.cell_size);
        gm::wire::codec::writeValue(_buf, obj.cell_height);
        gm::wire::codec::writeValue(_buf, obj.region_min_size);
        gm::wire::codec::writeValue(_buf, obj.region_merge_size);
        gm::wire::codec::writeValue(_buf, obj.edge_max_len);
        gm::wire::codec::writeValue(_buf, obj.edge_max_error);
        gm::wire::codec::writeValue(_buf, obj.verts_per_poly);
        gm::wire::codec::writeValue(_buf, obj.detail_sample_dist);
        gm::wire::codec::writeValue(_buf, obj.detail_sample_max_error);
        gm::wire::codec::writeValue(_buf, obj.partition);
        gm::wire::codec::writeValue(_buf, obj.tile_size);
        gm::wire::codec::writeValue(_buf, obj.obstacles);
        gm::wire::codec::writeValue(_buf, obj.max_obstacles);
        gm::wire::codec::writeValue(_buf, obj.max_layers);
        gm::wire::codec::writeValue(_buf, obj.filter_low_hanging_obstacles);
        gm::wire::codec::writeValue(_buf, obj.filter_ledge_spans);
        gm::wire::codec::writeValue(_buf, obj.filter_walkable_low_height_spans);
        gm::wire::codec::writeValue(_buf, obj.two_sided);
        gm::wire::codec::writeValue(_buf, obj.bounds_min_x);
        gm::wire::codec::writeValue(_buf, obj.bounds_min_y);
        gm::wire::codec::writeValue(_buf, obj.bounds_min_z);
        gm::wire::codec::writeValue(_buf, obj.bounds_max_x);
        gm::wire::codec::writeValue(_buf, obj.bounds_max_y);
        gm::wire::codec::writeValue(_buf, obj.bounds_max_z);
        gm::wire::codec::writeValue(_buf, obj.max_nodes);
    }

    template<>
    inline gm_structs::RecastConfig readValue<gm_structs::RecastConfig>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastConfig obj;
        obj.axes = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.agent_radius = gm::wire::codec::readOptional<double>(_buf);
        obj.agent_height = gm::wire::codec::readOptional<double>(_buf);
        obj.agent_max_climb = gm::wire::codec::readOptional<double>(_buf);
        obj.agent_max_slope = gm::wire::codec::readOptional<double>(_buf);
        obj.cell_size = gm::wire::codec::readOptional<double>(_buf);
        obj.cell_height = gm::wire::codec::readOptional<double>(_buf);
        obj.region_min_size = gm::wire::codec::readOptional<double>(_buf);
        obj.region_merge_size = gm::wire::codec::readOptional<double>(_buf);
        obj.edge_max_len = gm::wire::codec::readOptional<double>(_buf);
        obj.edge_max_error = gm::wire::codec::readOptional<double>(_buf);
        obj.verts_per_poly = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.detail_sample_dist = gm::wire::codec::readOptional<double>(_buf);
        obj.detail_sample_max_error = gm::wire::codec::readOptional<double>(_buf);
        obj.partition = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.tile_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.obstacles = gm::wire::codec::readOptional<bool>(_buf);
        obj.max_obstacles = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_layers = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.filter_low_hanging_obstacles = gm::wire::codec::readOptional<bool>(_buf);
        obj.filter_ledge_spans = gm::wire::codec::readOptional<bool>(_buf);
        obj.filter_walkable_low_height_spans = gm::wire::codec::readOptional<bool>(_buf);
        obj.two_sided = gm::wire::codec::readOptional<bool>(_buf);
        obj.bounds_min_x = gm::wire::codec::readOptional<double>(_buf);
        obj.bounds_min_y = gm::wire::codec::readOptional<double>(_buf);
        obj.bounds_min_z = gm::wire::codec::readOptional<double>(_buf);
        obj.bounds_max_x = gm::wire::codec::readOptional<double>(_buf);
        obj.bounds_max_y = gm::wire::codec::readOptional<double>(_buf);
        obj.bounds_max_z = gm::wire::codec::readOptional<double>(_buf);
        obj.max_nodes = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastGeomInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastGeomInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.axes);
        gm::wire::codec::writeValue(_buf, obj.parts);
        gm::wire::codec::writeValue(_buf, obj.triangles);
        gm::wire::codec::writeValue(_buf, obj.vertices);
        gm::wire::codec::writeValue(_buf, obj.volumes);
        gm::wire::codec::writeValue(_buf, obj.links);
        gm::wire::codec::writeValue(_buf, obj.min_x);
        gm::wire::codec::writeValue(_buf, obj.min_y);
        gm::wire::codec::writeValue(_buf, obj.min_z);
        gm::wire::codec::writeValue(_buf, obj.max_x);
        gm::wire::codec::writeValue(_buf, obj.max_y);
        gm::wire::codec::writeValue(_buf, obj.max_z);
    }

    template<>
    inline gm_structs::RecastGeomInfo readValue<gm_structs::RecastGeomInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastGeomInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.axes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.parts = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.vertices = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.volumes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.links = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.min_x = gm::wire::codec::readValue<double>(_buf);
        obj.min_y = gm::wire::codec::readValue<double>(_buf);
        obj.min_z = gm::wire::codec::readValue<double>(_buf);
        obj.max_x = gm::wire::codec::readValue<double>(_buf);
        obj.max_y = gm::wire::codec::readValue<double>(_buf);
        obj.max_z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastNavMeshInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastNavMeshInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.axes);
        gm::wire::codec::writeValue(_buf, obj.tiles);
        gm::wire::codec::writeValue(_buf, obj.tiles_x);
        gm::wire::codec::writeValue(_buf, obj.tiles_y);
        gm::wire::codec::writeValue(_buf, obj.polys);
        gm::wire::codec::writeValue(_buf, obj.verts);
        gm::wire::codec::writeValue(_buf, obj.links);
        gm::wire::codec::writeValue(_buf, obj.obstacles);
        gm::wire::codec::writeValue(_buf, obj.max_obstacles);
        gm::wire::codec::writeValue(_buf, obj.cell_size);
        gm::wire::codec::writeValue(_buf, obj.cell_height);
        gm::wire::codec::writeValue(_buf, obj.tile_size);
        gm::wire::codec::writeValue(_buf, obj.agent_radius);
        gm::wire::codec::writeValue(_buf, obj.agent_height);
        gm::wire::codec::writeValue(_buf, obj.agent_max_climb);
        gm::wire::codec::writeValue(_buf, obj.min_x);
        gm::wire::codec::writeValue(_buf, obj.min_y);
        gm::wire::codec::writeValue(_buf, obj.min_z);
        gm::wire::codec::writeValue(_buf, obj.max_x);
        gm::wire::codec::writeValue(_buf, obj.max_y);
        gm::wire::codec::writeValue(_buf, obj.max_z);
        gm::wire::codec::writeValue(_buf, obj.data_size);
        gm::wire::codec::writeValue(_buf, obj.cache_size);
        gm::wire::codec::writeValue(_buf, obj.build_ms);
        gm::wire::codec::writeValue(_buf, obj.input_triangles);
        gm::wire::codec::writeValue(_buf, obj.walkable_triangles);
    }

    template<>
    inline gm_structs::RecastNavMeshInfo readValue<gm_structs::RecastNavMeshInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastNavMeshInfo obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.axes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tiles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tiles_x = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tiles_y = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.polys = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.verts = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.links = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.obstacles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.max_obstacles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.cell_size = gm::wire::codec::readValue<double>(_buf);
        obj.cell_height = gm::wire::codec::readValue<double>(_buf);
        obj.tile_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.agent_radius = gm::wire::codec::readValue<double>(_buf);
        obj.agent_height = gm::wire::codec::readValue<double>(_buf);
        obj.agent_max_climb = gm::wire::codec::readValue<double>(_buf);
        obj.min_x = gm::wire::codec::readValue<double>(_buf);
        obj.min_y = gm::wire::codec::readValue<double>(_buf);
        obj.min_z = gm::wire::codec::readValue<double>(_buf);
        obj.max_x = gm::wire::codec::readValue<double>(_buf);
        obj.max_y = gm::wire::codec::readValue<double>(_buf);
        obj.max_z = gm::wire::codec::readValue<double>(_buf);
        obj.data_size = gm::wire::codec::readValue<double>(_buf);
        obj.cache_size = gm::wire::codec::readValue<double>(_buf);
        obj.build_ms = gm::wire::codec::readValue<double>(_buf);
        obj.input_triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.walkable_triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastBuildResult>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastBuildResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.navmesh);
        gm::wire::codec::writeValue(_buf, obj.build_ms);
    }

    template<>
    inline gm_structs::RecastBuildResult readValue<gm_structs::RecastBuildResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastBuildResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.navmesh = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.build_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.found);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.poly);
        gm::wire::codec::writeValue(_buf, obj.over_poly);
        gm::wire::codec::writeValue(_buf, obj.area);
    }

    template<>
    inline gm_structs::RecastPoint readValue<gm_structs::RecastPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastPoint obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.found = gm::wire::codec::readValue<bool>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.poly = gm::wire::codec::readValue<double>(_buf);
        obj.over_poly = gm::wire::codec::readValue<bool>(_buf);
        obj.area = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastPathResult>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastPathResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.found);
        gm::wire::codec::writeValue(_buf, obj.partial);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.total);
        gm::wire::codec::writeValue(_buf, obj.length);
        gm::wire::codec::writeValue(_buf, obj.polys);
        gm::wire::codec::writeValue(_buf, obj.start_x);
        gm::wire::codec::writeValue(_buf, obj.start_y);
        gm::wire::codec::writeValue(_buf, obj.start_z);
        gm::wire::codec::writeValue(_buf, obj.end_x);
        gm::wire::codec::writeValue(_buf, obj.end_y);
        gm::wire::codec::writeValue(_buf, obj.end_z);
    }

    template<>
    inline gm_structs::RecastPathResult readValue<gm_structs::RecastPathResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastPathResult obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.found = gm::wire::codec::readValue<bool>(_buf);
        obj.partial = gm::wire::codec::readValue<bool>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.total = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.length = gm::wire::codec::readValue<double>(_buf);
        obj.polys = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.start_x = gm::wire::codec::readValue<double>(_buf);
        obj.start_y = gm::wire::codec::readValue<double>(_buf);
        obj.start_z = gm::wire::codec::readValue<double>(_buf);
        obj.end_x = gm::wire::codec::readValue<double>(_buf);
        obj.end_y = gm::wire::codec::readValue<double>(_buf);
        obj.end_z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastRaycastResult>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastRaycastResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.hit);
        gm::wire::codec::writeValue(_buf, obj.t);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.nx);
        gm::wire::codec::writeValue(_buf, obj.ny);
        gm::wire::codec::writeValue(_buf, obj.nz);
    }

    template<>
    inline gm_structs::RecastRaycastResult readValue<gm_structs::RecastRaycastResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastRaycastResult obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.hit = gm::wire::codec::readValue<bool>(_buf);
        obj.t = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.nx = gm::wire::codec::readValue<double>(_buf);
        obj.ny = gm::wire::codec::readValue<double>(_buf);
        obj.nz = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastWallResult>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastWallResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.found);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.nx);
        gm::wire::codec::writeValue(_buf, obj.ny);
        gm::wire::codec::writeValue(_buf, obj.nz);
    }

    template<>
    inline gm_structs::RecastWallResult readValue<gm_structs::RecastWallResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastWallResult obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.found = gm::wire::codec::readValue<bool>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.nx = gm::wire::codec::readValue<double>(_buf);
        obj.ny = gm::wire::codec::readValue<double>(_buf);
        obj.nz = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastAgentParams>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastAgentParams& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.radius);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.max_speed);
        gm::wire::codec::writeValue(_buf, obj.max_acceleration);
        gm::wire::codec::writeValue(_buf, obj.collision_query_range);
        gm::wire::codec::writeValue(_buf, obj.path_optimization_range);
        gm::wire::codec::writeValue(_buf, obj.separation_weight);
        gm::wire::codec::writeValue(_buf, obj.anticipate_turns);
        gm::wire::codec::writeValue(_buf, obj.obstacle_avoidance);
        gm::wire::codec::writeValue(_buf, obj.separation);
        gm::wire::codec::writeValue(_buf, obj.optimize_visibility);
        gm::wire::codec::writeValue(_buf, obj.optimize_topology);
        gm::wire::codec::writeValue(_buf, obj.avoidance_quality);
        gm::wire::codec::writeValue(_buf, obj.filter);
    }

    template<>
    inline gm_structs::RecastAgentParams readValue<gm_structs::RecastAgentParams>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastAgentParams obj;
        obj.radius = gm::wire::codec::readOptional<double>(_buf);
        obj.height = gm::wire::codec::readOptional<double>(_buf);
        obj.max_speed = gm::wire::codec::readOptional<double>(_buf);
        obj.max_acceleration = gm::wire::codec::readOptional<double>(_buf);
        obj.collision_query_range = gm::wire::codec::readOptional<double>(_buf);
        obj.path_optimization_range = gm::wire::codec::readOptional<double>(_buf);
        obj.separation_weight = gm::wire::codec::readOptional<double>(_buf);
        obj.anticipate_turns = gm::wire::codec::readOptional<bool>(_buf);
        obj.obstacle_avoidance = gm::wire::codec::readOptional<bool>(_buf);
        obj.separation = gm::wire::codec::readOptional<bool>(_buf);
        obj.optimize_visibility = gm::wire::codec::readOptional<bool>(_buf);
        obj.optimize_topology = gm::wire::codec::readOptional<bool>(_buf);
        obj.avoidance_quality = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.filter = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastAvoidanceParams>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastAvoidanceParams& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.vel_bias);
        gm::wire::codec::writeValue(_buf, obj.weight_desired_velocity);
        gm::wire::codec::writeValue(_buf, obj.weight_current_velocity);
        gm::wire::codec::writeValue(_buf, obj.weight_side);
        gm::wire::codec::writeValue(_buf, obj.weight_time_of_impact);
        gm::wire::codec::writeValue(_buf, obj.horizon_time);
        gm::wire::codec::writeValue(_buf, obj.grid_size);
        gm::wire::codec::writeValue(_buf, obj.adaptive_divisions);
        gm::wire::codec::writeValue(_buf, obj.adaptive_rings);
        gm::wire::codec::writeValue(_buf, obj.adaptive_depth);
    }

    template<>
    inline gm_structs::RecastAvoidanceParams readValue<gm_structs::RecastAvoidanceParams>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastAvoidanceParams obj;
        obj.vel_bias = gm::wire::codec::readOptional<double>(_buf);
        obj.weight_desired_velocity = gm::wire::codec::readOptional<double>(_buf);
        obj.weight_current_velocity = gm::wire::codec::readOptional<double>(_buf);
        obj.weight_side = gm::wire::codec::readOptional<double>(_buf);
        obj.weight_time_of_impact = gm::wire::codec::readOptional<double>(_buf);
        obj.horizon_time = gm::wire::codec::readOptional<double>(_buf);
        obj.grid_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.adaptive_divisions = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.adaptive_rings = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.adaptive_depth = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RecastAgent>(gm::byteio::IByteWriter& _buf, const gm_structs::RecastAgent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.active);
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.target_state);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.vx);
        gm::wire::codec::writeValue(_buf, obj.vy);
        gm::wire::codec::writeValue(_buf, obj.vz);
        gm::wire::codec::writeValue(_buf, obj.speed);
        gm::wire::codec::writeValue(_buf, obj.target_x);
        gm::wire::codec::writeValue(_buf, obj.target_y);
        gm::wire::codec::writeValue(_buf, obj.target_z);
        gm::wire::codec::writeValue(_buf, obj.remaining);
        gm::wire::codec::writeValue(_buf, obj.partial);
        gm::wire::codec::writeValue(_buf, obj.neighbours);
        gm::wire::codec::writeValue(_buf, obj.poly);
    }

    template<>
    inline gm_structs::RecastAgent readValue<gm_structs::RecastAgent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RecastAgent obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.active = gm::wire::codec::readValue<bool>(_buf);
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.target_state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.vx = gm::wire::codec::readValue<double>(_buf);
        obj.vy = gm::wire::codec::readValue<double>(_buf);
        obj.vz = gm::wire::codec::readValue<double>(_buf);
        obj.speed = gm::wire::codec::readValue<double>(_buf);
        obj.target_x = gm::wire::codec::readValue<double>(_buf);
        obj.target_y = gm::wire::codec::readValue<double>(_buf);
        obj.target_z = gm::wire::codec::readValue<double>(_buf);
        obj.remaining = gm::wire::codec::readValue<double>(_buf);
        obj.partial = gm::wire::codec::readValue<bool>(_buf);
        obj.neighbours = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.poly = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::RecastConfig>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastGeomInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastNavMeshInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastBuildResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastPathResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastRaycastResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastWallResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastAgentParams>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastAvoidanceParams>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::RecastAgent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

std::string recast_get_version();
std::int32_t recast_last_error_code();
std::string recast_last_error();
bool recast_is_valid(std::int32_t handle);
void recast_destroy_all();
void recast_set_seed(double seed);
std::int32_t recast_geom_create();
std::int32_t recast_geom_destroy(std::int32_t geom);
std::int32_t recast_geom_clear(std::int32_t geom);
std::int32_t recast_geom_set_axes(std::int32_t geom, std::int32_t axes);
std::int32_t recast_geom_set_transform(std::int32_t geom, double m0, double m1, double m2, double m3, double m4, double m5, double m6, double m7, double m8, double m9, double m10, double m11, double m12, double m13, double m14, double m15);
std::int32_t recast_geom_reset_transform(std::int32_t geom);
std::int32_t recast_geom_add_triangles(std::int32_t geom, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t vertex_count, std::int32_t stride, std::int32_t area);
std::int32_t recast_geom_add_triangles_2d(std::int32_t geom, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t vertex_count, std::int32_t stride, double height, std::int32_t area);
std::int32_t recast_geom_add_indexed(std::int32_t geom, gm::wire::GMBuffer vertices, std::int32_t vertex_offset, std::int32_t vertex_count, std::int32_t stride, gm::wire::GMBuffer indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_size, std::int32_t area);
std::int32_t recast_geom_add_box(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t area);
std::int32_t recast_geom_add_rect(std::int32_t geom, double a1, double b1, double a2, double b2, double height, std::int32_t area);
std::int32_t recast_geom_add_area_box(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t area);
std::int32_t recast_geom_add_area_polygon(std::int32_t geom, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t point_count, double h1, double h2, std::int32_t area);
std::int32_t recast_geom_add_link(std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2, double radius, bool bidirectional, std::int32_t area, std::int32_t flags);
std::int32_t recast_geom_remove(std::int32_t geom, std::int32_t part);
std::int32_t recast_geom_set_enabled(std::int32_t geom, std::int32_t part, bool enabled);
std::int32_t recast_geom_set_area_flags(std::int32_t geom, std::int32_t area, std::int32_t flags);
gm_structs::RecastGeomInfo recast_geom_get_info(std::int32_t geom);
std::int32_t recast_navmesh_build(std::int32_t geom, const std::optional<gm_structs::RecastConfig>& config);
std::int32_t recast_navmesh_build_async(std::int32_t geom, const std::optional<gm_structs::RecastConfig>& config, const gm::wire::GMFunction& callback);
std::int32_t recast_navmesh_destroy(std::int32_t navmesh);
gm_structs::RecastNavMeshInfo recast_navmesh_get_info(std::int32_t navmesh);
std::int32_t recast_navmesh_rebuild_area(std::int32_t navmesh, std::int32_t geom, double x1, double y1, double z1, double x2, double y2, double z2);
std::int32_t recast_navmesh_rebuild_tile(std::int32_t navmesh, std::int32_t geom, std::int32_t tx, std::int32_t ty);
std::int32_t recast_navmesh_remove_tile(std::int32_t navmesh, std::int32_t tx, std::int32_t ty);
std::int32_t recast_navmesh_tile_x(std::int32_t navmesh, double x, double y, double z);
std::int32_t recast_navmesh_tile_y(std::int32_t navmesh, double x, double y, double z);
std::int32_t recast_navmesh_update(std::int32_t navmesh, double dt);
std::int32_t recast_navmesh_set_query_extents(std::int32_t navmesh, double horizontal, double vertical);
std::int32_t recast_navmesh_set_area_flags(std::int32_t navmesh, std::int32_t area, std::int32_t flags);
std::int32_t recast_navmesh_save_size(std::int32_t navmesh);
std::int32_t recast_navmesh_save(std::int32_t navmesh, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t recast_navmesh_load(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t recast_poly_get_flags(std::int32_t navmesh, double poly);
std::int32_t recast_poly_set_flags(std::int32_t navmesh, double poly, std::int32_t flags);
std::int32_t recast_poly_get_area(std::int32_t navmesh, double poly);
std::int32_t recast_poly_set_area(std::int32_t navmesh, double poly, std::int32_t area);
double recast_obstacle_add_cylinder(std::int32_t navmesh, double x, double y, double z, double radius, double height);
double recast_obstacle_add_box(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2);
double recast_obstacle_add_oriented_box(std::int32_t navmesh, double x, double y, double z, double half_x, double half_y, double half_z, double angle);
std::int32_t recast_obstacle_remove(std::int32_t navmesh, double obstacle);
std::int32_t recast_obstacle_remove_all(std::int32_t navmesh);
std::int32_t recast_filter_create();
std::int32_t recast_filter_destroy(std::int32_t filter);
std::int32_t recast_filter_set_area_cost(std::int32_t filter, std::int32_t area, double cost);
double recast_filter_get_area_cost(std::int32_t filter, std::int32_t area);
std::int32_t recast_filter_set_include_flags(std::int32_t filter, std::int32_t flags);
std::int32_t recast_filter_set_exclude_flags(std::int32_t filter, std::int32_t flags);
std::int32_t recast_filter_get_include_flags(std::int32_t filter);
std::int32_t recast_filter_get_exclude_flags(std::int32_t filter);
gm_structs::RecastPoint recast_find_nearest(std::int32_t navmesh, double x, double y, double z, double horizontal, double vertical, std::int32_t filter);
gm_structs::RecastPathResult recast_find_path(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t filter, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t max_points, std::int32_t options);
gm_structs::RecastRaycastResult recast_raycast(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t filter);
gm_structs::RecastPoint recast_random_point(std::int32_t navmesh, std::int32_t filter);
gm_structs::RecastPoint recast_random_point_around(std::int32_t navmesh, double x, double y, double z, double radius, std::int32_t filter);
gm_structs::RecastPoint recast_move_along_surface(std::int32_t navmesh, double x1, double y1, double z1, double x2, double y2, double z2, std::int32_t filter);
gm_structs::RecastWallResult recast_distance_to_wall(std::int32_t navmesh, double x, double y, double z, double max_radius, std::int32_t filter);
std::int32_t recast_crowd_create(std::int32_t navmesh, std::int32_t max_agents, double max_agent_radius);
std::int32_t recast_crowd_destroy(std::int32_t crowd);
std::int32_t recast_crowd_set_filter(std::int32_t crowd, std::int32_t slot, std::int32_t filter);
std::int32_t recast_crowd_set_avoidance(std::int32_t crowd, std::int32_t slot, const gm_structs::RecastAvoidanceParams& params);
std::int32_t recast_crowd_add_agent(std::int32_t crowd, double x, double y, double z, const std::optional<gm_structs::RecastAgentParams>& params);
std::int32_t recast_crowd_remove_agent(std::int32_t crowd, std::int32_t agent);
std::int32_t recast_crowd_set_agent_params(std::int32_t crowd, std::int32_t agent, const gm_structs::RecastAgentParams& params);
std::int32_t recast_crowd_set_target(std::int32_t crowd, std::int32_t agent, double x, double y, double z);
std::int32_t recast_crowd_set_target_all(std::int32_t crowd, double x, double y, double z);
std::int32_t recast_crowd_set_velocity(std::int32_t crowd, std::int32_t agent, double vx, double vy, double vz);
std::int32_t recast_crowd_stop(std::int32_t crowd, std::int32_t agent);
std::int32_t recast_crowd_teleport(std::int32_t crowd, std::int32_t agent, double x, double y, double z);
std::int32_t recast_crowd_update(std::int32_t crowd, double dt);
gm_structs::RecastAgent recast_crowd_get_agent(std::int32_t crowd, std::int32_t agent);
std::int32_t recast_crowd_agent_count(std::int32_t crowd);
std::int32_t recast_crowd_max_agents(std::int32_t crowd);
std::int32_t recast_crowd_read_agents(std::int32_t crowd, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t recast_debug_build(std::int32_t handle, std::int32_t what, std::int32_t flags);
std::int32_t recast_debug_read(gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t recast_debug_set_area_color(std::int32_t area, double colour, double alpha);
