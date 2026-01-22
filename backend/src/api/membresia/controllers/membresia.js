"use strict";

/**
 * membresia controller
 */

const { createCoreController } = require("@strapi/strapi").factories;

module.exports = createCoreController(
  "api::membresia.membresia",
  ({ strapi }) => ({
    // Crear membresía desde Apple Pay/Google Pay
    async createMembershipFromNativePayment(ctx) {
      const { userId, planType, transactionId, platform, amount, startDate, endDate } = ctx.request.body;
      
      try {
        // Validar datos requeridos
        if (!userId || !planType || !transactionId || !platform || !startDate || !endDate) {
          return ctx.badRequest("Faltan datos requeridos");
        }

        // Verificar que el usuario existe
        const user = await strapi.entityService.findOne(
          "plugin::users-permissions.user",
          userId
        );
        
        if (!user) {
          return ctx.badRequest("Usuario no encontrado");
        }

        // Buscar membresía existente
        const existingMembership = await strapi.entityService.findMany(
          "api::membresia.membresia",
          {
            filters: {
              users_permissions_user: {
                id: userId,
              },
            },
          }
        );

        const membershipData = {
          Id_Membresia: transactionId,
          Status: "active",
          type: planType, // "0" = mensual, "1" = 3 meses, "2" = 6 meses
          Start_Date: startDate.toString(),
          End_Date: endDate.toString(),
          Id_Customer: `${platform}_${transactionId}`,
          users_permissions_user: userId,
        };

        let result;
        if (existingMembership.length === 0) {
          // Crear nueva membresía
          result = await strapi.entityService.create("api::membresia.membresia", {
            data: membershipData,
          });
        } else {
          // Actualizar membresía existente
          result = await strapi.entityService.update(
            "api::membresia.membresia",
            existingMembership[0].id,
            {
              data: membershipData,
            }
          );
        }

        ctx.send({
          success: true,
          message: "Membresía creada exitosamente",
          data: result
        });
      } catch (error) {
        console.error("Error creating membership:", error);
        ctx.badRequest("Error al crear la membresía");
      }
    },

    // Verificar estado de pago (para validación con Apple/Google)
    async verifyPaymentStatus(ctx) {
      const { transactionId, platform } = ctx.request.body;
      
      try {
        if (!transactionId || !platform) {
          return ctx.badRequest("Faltan datos requeridos");
        }

        const membership = await strapi.entityService.findMany(
          "api::membresia.membresia",
          {
            filters: {
              Id_Membresia: transactionId,
            },
          }
        );

        if (membership.length > 0) {
          ctx.send({
            success: true,
            membership: membership[0],
          });
        } else {
          ctx.send({
            success: false,
            message: "Transacción no encontrada",
          });
        }
      } catch (error) {
        console.error("Error verifying payment:", error);
        ctx.badRequest("Error al verificar el pago");
      }
    },

    // Cancelar membresía
    async cancelMembership(ctx) {
      const { userId } = ctx.request.body;
      
      try {
        if (!userId) {
          return ctx.badRequest("ID de usuario requerido");
        }

        const membership = await strapi.entityService.findMany(
          "api::membresia.membresia",
          {
            filters: {
              users_permissions_user: {
                id: userId,
              },
            },
          }
        );

        if (membership.length > 0) {
          await strapi.entityService.update(
            "api::membresia.membresia",
            membership[0].id,
            {
              data: {
                Status: "canceled",
                End_Date: Math.floor(Date.now() / 1000).toString(),
              },
            }
          );
        }

        ctx.send({
          success: true,
          message: "Membresía cancelada exitosamente",
        });
      } catch (error) {
        console.error("Error canceling membership:", error);
        ctx.badRequest("Error al cancelar la membresía");
      }
    },

    // Renovar membresía
    async renewMembership(ctx) {
      const { userId, planType, transactionId, platform, endDate } = ctx.request.body;
      
      try {
        if (!userId || !planType || !transactionId || !platform || !endDate) {
          return ctx.badRequest("Faltan datos requeridos");
        }

        const membership = await strapi.entityService.findMany(
          "api::membresia.membresia",
          {
            filters: {
              users_permissions_user: {
                id: userId,
              },
            },
          }
        );

        if (membership.length > 0) {
          await strapi.entityService.update(
            "api::membresia.membresia",
            membership[0].id,
            {
              data: {
                Id_Membresia: transactionId,
                Status: "active",
                type: planType,
                End_Date: endDate.toString(),
                Id_Customer: `${platform}_${transactionId}`,
              },
            }
          );
        }

        ctx.send({
          success: true,
          message: "Membresía renovada exitosamente",
        });
      } catch (error) {
        console.error("Error renewing membership:", error);
        ctx.badRequest("Error al renovar la membresía");
      }
    },

    // Obtener productos disponibles (para configurar en App Store/Play Store)
    async getAvailableProducts(ctx) {
      ctx.send({
        products: [
          {
            id: "monthly_subscription",
            name: "Suscripción Mensual",
            price: "99.00",
            currency: "MXN",
            type: "0",
            description: "Acceso completo por 1 mes con renovación automática",
            features: [
              "Simulador completo de 280 preguntas",
              "Examen personalizado",
              "Retroalimentación detallada",
              "Estadísticas de progreso",
              "Flashcards por especialidad",
              "Escalas y criterios diagnósticos",
              "Guías de Práctica Clínica"
            ]
          },
          {
            id: "three_months_subscription",
            name: "Suscripción 3 Meses",
            price: "249.00",
            currency: "MXN",
            type: "1",
            description: "Acceso completo por 3 meses",
            features: [
              "Simulador completo de 280 preguntas",
              "Examen personalizado",
              "Retroalimentación detallada",
              "Estadísticas de progreso",
              "Flashcards por especialidad",
              "Escalas y criterios diagnósticos",
              "Guías de Práctica Clínica",
              "Examen visual personalizado"
            ]
          },
          {
            id: "six_months_subscription",
            name: "Suscripción 6 Meses",
            price: "499.00",
            currency: "MXN",
            type: "2",
            description: "Acceso completo por 6 meses",
            features: [
              "Simulador completo de 280 preguntas",
              "Examen personalizado",
              "Retroalimentación detallada",
              "Estadísticas de progreso",
              "Flashcards por especialidad",
              "Escalas y criterios diagnósticos",
              "Guías de Práctica Clínica",
              "Examen visual personalizado",
              "Contenido premium exclusivo"
            ]
          }
        ]
      });
    },

    // Obtener estado de membresía del usuario
    async getUserMembership(ctx) {
      const { userId } = ctx.params;
      
      try {
        if (!userId) {
          return ctx.badRequest("ID de usuario requerido");
        }

        const membership = await strapi.entityService.findMany(
          "api::membresia.membresia",
          {
            filters: {
              users_permissions_user: {
                id: userId,
              },
            },
          }
        );

        if (membership.length > 0) {
          const membershipData = membership[0];
          const currentTime = Math.floor(Date.now() / 1000);
          const endDate = parseInt(membershipData.End_Date);
          
          const isActive = membershipData.Status === "active" && currentTime <= endDate;
          
          ctx.send({
            success: true,
            membership: {
              ...membershipData,
              isActive,
              daysRemaining: isActive ? Math.ceil((endDate - currentTime) / 86400) : 0
            }
          });
        } else {
          ctx.send({
            success: true,
            membership: null
          });
        }
      } catch (error) {
        console.error("Error getting user membership:", error);
        ctx.badRequest("Error al obtener la membresía del usuario");
      }
    }
  })
);
